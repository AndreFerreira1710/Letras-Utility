import 'dotenv/config';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
const currentDir = path.dirname(fileURLToPath(import.meta.url));
const serverRootDir = path.resolve(currentDir, '..', '..');
const mobileRootDir = path.resolve(serverRootDir, '..');
function resolveDesktopRootDir() {
    const fromEnv = (process.env.DESKTOP_PROJECT_DIR || '').trim();
    if (fromEnv)
        return path.resolve(fromEnv);
    const parentDir = path.resolve(mobileRootDir, '..');
    if (fs.existsSync(path.join(parentDir, 'DATA', 'LETRAS.FDB'))) {
        return parentDir;
    }
    const siblingDesktop = path.join(parentDir, 'Letras Utility');
    if (fs.existsSync(siblingDesktop)) {
        return siblingDesktop;
    }
    return parentDir;
}
const projectRootDir = resolveDesktopRootDir();
function resolveWebDistDir() {
    const fromEnv = (process.env.WEB_DIST_DIR || '').trim();
    if (fromEnv)
        return path.resolve(fromEnv);
    const angularDist = path.join(mobileRootDir, 'app', 'dist', 'letras-mobile', 'browser');
    if (fs.existsSync(angularDist))
        return angularDist;
    const packagedWeb = path.join(mobileRootDir, 'web');
    if (fs.existsSync(packagedWeb))
        return packagedWeb;
    return angularDist;
}
const wmbSqlite = process.env.WMB_SQLITE_PATH || path.join(projectRootDir, 'DATA', 'wmb_index.db');
export const env = {
    host: process.env.SERVER_HOST || '0.0.0.0',
    port: Number(process.env.SERVER_PORT || 3001),
    web: {
        port: Number(process.env.WEB_PORT || 3002),
        enabled: /^(1|true|yes|sim|on)$/i.test(process.env.WEB_ENABLED || ''),
        distDir: resolveWebDistDir(),
    },
    corsOrigins: (process.env.CORS_ORIGINS || '')
        .split(',')
        .map((s) => s.trim())
        .filter(Boolean),
    firebird: {
        host: process.env.FIREBIRD_HOST || '127.0.0.1',
        port: Number(process.env.FIREBIRD_PORT || 3050),
        database: process.env.FIREBIRD_DATABASE || path.join(projectRootDir, 'DATA', 'LETRAS.FDB'),
        user: process.env.FIREBIRD_USER || 'SYSDBA',
        password: process.env.FIREBIRD_PASSWORD || 'masterkey',
        poolSize: Math.max(2, Math.min(30, Number(process.env.FIREBIRD_POOL_SIZE || 10))),
    },
    paths: {
        /** pasta do LetrasUtility.exe: a que tem DATA dentro */
        desktopDir: process.env.DESKTOP_PROJECT_DIR ? projectRootDir : path.resolve(wmbSqlite, '..', '..'),
        wmbSqlite,
        hinosDir: process.env.HINOS_DIR || path.join(projectRootDir, '02 - Hinos Luma Uberlândia'),
        destaquesDir: process.env.DESTAQUES_DIR || path.join(projectRootDir, 'DESTAQUES'),
        uploadsDir: process.env.UPLOADS_DIR || path.join(projectRootDir, 'MOBILE_UPLOADS'),
        backgroundHino: process.env.BACKGROUND_HINO_PATH || path.join(projectRootDir, 'background_hino.png'),
        sessionSecretFile: path.join(serverRootDir, '.session_secret'),
        internalSecretFile: path.join(serverRootDir, '.internal_secret'),
    },
    desktopBridge: {
        baseUrl: process.env.DESKTOP_WEB_URL || 'http://127.0.0.1:8088',
        pin: process.env.DESKTOP_WEB_PIN || '',
    },
};
