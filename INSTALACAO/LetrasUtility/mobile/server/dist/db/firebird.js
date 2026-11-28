import Firebird from 'node-firebird';
import { env } from '../config/env.js';
export const firebirdOptions = {
    host: env.firebird.host,
    port: env.firebird.port,
    database: env.firebird.database,
    user: env.firebird.user,
    password: env.firebird.password,
    lowercase_keys: false,
    pageSize: 4096,
    retryConnectionInterval: 1000,
};
let poolInstance = null;
function getPool() {
    if (!poolInstance) {
        poolInstance = Firebird.pool(env.firebird.poolSize, firebirdOptions);
    }
    return poolInstance;
}
function readBlobValue(blobFn) {
    return new Promise((resolve, reject) => {
        if (typeof blobFn !== 'function') {
            return resolve(blobFn == null ? '' : String(blobFn));
        }
        blobFn((err, _name, eventEmitter) => {
            if (err)
                return reject(err);
            const chunks = [];
            eventEmitter.on('data', (chunk) => {
                chunks.push(Buffer.isBuffer(chunk) ? chunk : Buffer.from(chunk));
            });
            eventEmitter.on('end', () => {
                resolve(Buffer.concat(chunks).toString('utf8'));
            });
            eventEmitter.on('error', (streamErr) => reject(streamErr));
        });
    });
}
async function normalizeRow(row) {
    const out = {};
    for (const [key, val] of Object.entries(row)) {
        if (typeof val === 'function') {
            out[key] = await readBlobValue(val);
        }
        else if (Buffer.isBuffer(val)) {
            out[key] = val.toString('utf8');
        }
        else if (typeof val === 'string') {
            out[key] = val;
        }
        else {
            out[key] = val;
        }
    }
    return out;
}
export function fbQuery(sql, params = []) {
    return new Promise((resolve, reject) => {
        getPool().get((poolErr, db) => {
            if (poolErr || !db) {
                return reject(poolErr || new Error('Falha ao conectar ao Firebird 2.5'));
            }
            db.query(sql, params, async (queryErr, rows) => {
                if (queryErr) {
                    db.detach();
                    return reject(queryErr);
                }
                try {
                    const list = Array.isArray(rows) ? rows : [];
                    const normalized = [];
                    for (const r of list) {
                        normalized.push(await normalizeRow(r));
                    }
                    db.detach();
                    resolve(normalized);
                }
                catch (blobErr) {
                    db.detach();
                    reject(blobErr);
                }
            });
        });
    });
}
export async function fbQueryOne(sql, params = []) {
    const rows = await fbQuery(sql, params);
    return rows.length > 0 ? rows[0] : null;
}
export function fbExecute(sql, params = []) {
    return new Promise((resolve, reject) => {
        getPool().get((poolErr, db) => {
            if (poolErr || !db) {
                return reject(poolErr || new Error('Falha ao conectar ao Firebird 2.5'));
            }
            db.query(sql, params, (queryErr) => {
                db.detach();
                if (queryErr)
                    return reject(queryErr);
                resolve();
            });
        });
    });
}
export async function fbNextId(generatorName) {
    if (!/^[A-Z0-9_]+$/i.test(generatorName)) {
        throw new Error(`Generator invalido: ${generatorName}`);
    }
    const row = await fbQueryOne(`SELECT GEN_ID(${generatorName}, 1) AS ID FROM RDB$DATABASE`);
    return Number(row?.ID || 0);
}
export function fbTransaction(fn) {
    return new Promise((resolve, reject) => {
        getPool().get((poolErr, db) => {
            if (poolErr || !db) {
                return reject(poolErr || new Error('Falha ao conectar ao Firebird 2.5'));
            }
            db.transaction(Firebird.ISOLATION_READ_COMMITTED, async (txErr, tr) => {
                if (txErr || !tr) {
                    db.detach();
                    return reject(txErr || new Error('Falha ao iniciar transacao Firebird'));
                }
                const txHandle = {
                    query(sql, params = []) {
                        return new Promise((resQ, rejQ) => {
                            tr.query(sql, params, async (qErr, rows) => {
                                if (qErr)
                                    return rejQ(qErr);
                                try {
                                    const list = Array.isArray(rows) ? rows : [];
                                    const out = [];
                                    for (const r of list) {
                                        out.push(await normalizeRow(r));
                                    }
                                    resQ(out);
                                }
                                catch (bErr) {
                                    rejQ(bErr);
                                }
                            });
                        });
                    },
                    async queryOne(sql, params = []) {
                        const rows = await txHandle.query(sql, params);
                        return rows.length > 0 ? rows[0] : null;
                    },
                    execute(sql, params = []) {
                        return new Promise((resE, rejE) => {
                            tr.query(sql, params, (eErr) => {
                                if (eErr)
                                    return rejE(eErr);
                                resE();
                            });
                        });
                    },
                };
                try {
                    const result = await fn(txHandle);
                    tr.commit((cErr) => {
                        db.detach();
                        if (cErr)
                            return reject(cErr);
                        resolve(result);
                    });
                }
                catch (err) {
                    tr.rollback(() => {
                        db.detach();
                        reject(err);
                    });
                }
            });
        });
    });
}
export async function fbCheckHealth() {
    const t0 = Date.now();
    try {
        await fbQueryOne('SELECT 1 AS OK FROM RDB$DATABASE');
        return { online: true, latencyMs: Date.now() - t0 };
    }
    catch (err) {
        return {
            online: false,
            latencyMs: Date.now() - t0,
            error: err instanceof Error ? err.message : 'Erro Firebird',
        };
    }
}
export function destroyFirebirdPool() {
    return new Promise((resolve) => {
        const inst = poolInstance;
        poolInstance = null;
        if (!inst) {
            resolve();
            return;
        }
        let done = false;
        const finish = () => {
            if (!done) {
                done = true;
                resolve();
            }
        };
        const timer = setTimeout(finish, 3000);
        try {
            inst.destroy(() => {
                clearTimeout(timer);
                finish();
            });
        }
        catch {
            clearTimeout(timer);
            finish();
        }
    });
}
