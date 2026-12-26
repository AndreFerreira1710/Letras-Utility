import { spawn } from 'node:child_process';
import fsp from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import readline from 'node:readline';
import { env } from '../config/env.js';
const SCRIPT = path.join(env.paths.desktopDir, 'gemini_wmb_search.py');
const OCIOSO_MS = 10 * 60 * 1000;
/**
 * Um processo do motor de pesquisa das Mensagens (o mesmo script do desktop, em modo --daemon):
 * um pedido por vez, resposta gravada em arquivo cp1252.
 */
class ProcessoMotor {
    proc = null;
    fila = Promise.resolve();
    aoResponder = null;
    aoCair = null;
    descanso = null;
    pedido = 0;
    saida;
    constructor(nome) {
        this.saida = path.join(os.tmpdir(), `letras_wmb_${nome}_${process.pid}.txt`);
    }
    iniciar() {
        if (this.proc)
            return this.proc;
        const proc = spawn(process.env.PYTHON_EXE || 'python', ['-u', SCRIPT, '--daemon'], {
            cwd: env.paths.desktopDir,
            windowsHide: true,
            env: { ...process.env, PYTHONIOENCODING: 'utf-8' },
        });
        const caiu = (erro) => {
            if (this.proc === proc)
                this.proc = null;
            this.aoCair?.(erro);
        };
        proc.on('error', caiu);
        proc.on('exit', (cod) => caiu(new Error(`o motor de pesquisa encerrou (codigo ${cod})`)));
        proc.stdin.on('error', () => { });
        proc.stderr.resume();
        readline.createInterface({ input: proc.stdout }).on('line', (linha) => this.aoResponder?.(linha));
        this.proc = proc;
        return proc;
    }
    pedir(campos, esperaMs) {
        const vez = this.fila.then(() => this.executar(campos, esperaMs));
        this.fila = vez.catch(() => { });
        return vez;
    }
    async executar(campos, esperaMs) {
        if (this.descanso)
            clearTimeout(this.descanso);
        const id = ++this.pedido;
        let limite;
        try {
            await new Promise((resolve, reject) => {
                this.aoCair = reject;
                this.aoResponder = (linha) => {
                    let r;
                    try {
                        r = JSON.parse(linha);
                    }
                    catch {
                        return;
                    }
                    if (r.id !== id)
                        return;
                    if (r.ok)
                        resolve();
                    else
                        reject(new Error(r.error || 'o motor de pesquisa recusou o pedido'));
                };
                limite = setTimeout(() => {
                    this.encerrar(); // preso num pedido: o proximo nao pode esperar por ele
                    reject(new Error('o motor de pesquisa demorou demais para responder'));
                }, esperaMs);
                this.iniciar().stdin.write(`${JSON.stringify({ id, out: this.saida, ...campos })}\n`);
            });
            return new TextDecoder('windows-1252').decode(await fsp.readFile(this.saida));
        }
        finally {
            clearTimeout(limite);
            this.aoResponder = null;
            this.aoCair = null;
            this.descanso = setTimeout(() => this.encerrar(), OCIOSO_MS);
            this.descanso.unref();
        }
    }
    encerrar() {
        if (this.descanso)
            clearTimeout(this.descanso);
        const proc = this.proc;
        this.proc = null;
        proc?.kill();
        void fsp.rm(this.saida, { force: true }).catch(() => { });
    }
}
/** Separados: a consulta a IA leva ate meio minuto e nao pode segurar a busca por palavras. */
const local = new ProcessoMotor('local');
const ia = new ProcessoMotor('ia');
export const pedirMotorLocal = (campos, esperaMs) => local.pedir(campos, esperaMs);
export const pedirMotorIA = (campos, esperaMs) => ia.pedir(campos, esperaMs);
export function encerrarMotores() {
    local.encerrar();
    ia.encerrar();
}
