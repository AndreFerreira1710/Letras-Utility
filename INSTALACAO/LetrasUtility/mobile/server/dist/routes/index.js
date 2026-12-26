import { registerAuthRoutes } from './auth.routes.js';
import { registerCockpitRoutes } from './cockpit.routes.js';
import { registerHinosRoutes } from './hinos.routes.js';
import { registerBibliaWmbRoutes } from './biblia-wmb.routes.js';
import { registerDestaquesRoutes } from './destaques.routes.js';
import { registerAgendaRoutes } from './agenda.routes.js';
import { registerHistoricoRoutes } from './historico.routes.js';
import { registerConfigRoutes } from './config.routes.js';
import { registerLiveRoutes } from './live.routes.js';
import { registerVmixRoutes } from './vmix.routes.js';
import { registerImagensRoutes } from './imagens.routes.js';
import { registerDocumentosRoutes } from './documentos.routes.js';
export const MODULES_MANIFEST = [
    { key: 'auth', path: '/api/auth', fase: 1, status: 'ready', descricao: 'Login e validacao de OPERADORES' },
    { key: 'cockpit', path: '/api/cockpit', fase: 1, status: 'ready', descricao: 'KPIs, Dedicatoria e saude do sistema' },
    { key: 'hinos', path: '/api/hinos', fase: 1, status: 'ready', descricao: 'Busca de hinos, hinarios, letra e apresentador remoto' },
    { key: 'biblia-wmb', path: '/api/biblia', fase: 1, status: 'ready', descricao: 'Biblia ARC, Mensagens WMB, Estudos, Busca IA e projecao ao vivo' },
    { key: 'destaques', path: '/api/destaques', fase: 1, status: 'ready', descricao: 'Destaques do culto, snippets e exportacao TXT' },
    { key: 'agenda', path: '/api/agenda', fase: 1, status: 'ready', descricao: 'Agenda unificada heterogenea do culto + disparo ao vivo' },
    { key: 'historico', path: '/api/historico', fase: 1, status: 'ready', descricao: 'Historico de cultos e horarios semanais' },
    { key: 'config', path: '/api/config', fase: 1, status: 'ready', descricao: 'Operadores, horarios de culto e rede LAN' },
    { key: 'materias-vmix', path: '/api/vmix', fase: 2, status: 'ready', descricao: 'Estudio vMix Pro, Preview/Program, Overlays, GT Titles, PTZ, REC/LIVE e upload' },
    { key: 'imagens', path: '/api/imagens', fase: 2, status: 'ready', descricao: 'Visualizador de Imagens Pro, upload, zoom/pan, legenda e ponteiro laser' },
    { key: 'documentos', path: '/api/documentos', fase: 2, status: 'ready', descricao: 'Escala dos diaconos (somente leitura)' },
];
export async function registerModuleRoutes(app) {
    app.get('/api/modules', async () => ({
        ok: true,
        modules: MODULES_MANIFEST,
    }));
    await registerAuthRoutes(app);
    await registerCockpitRoutes(app);
    await registerHinosRoutes(app);
    await registerBibliaWmbRoutes(app);
    await registerDestaquesRoutes(app);
    await registerAgendaRoutes(app);
    await registerHistoricoRoutes(app);
    await registerConfigRoutes(app);
    await registerLiveRoutes(app);
    await registerVmixRoutes(app);
    await registerImagensRoutes(app);
    await registerDocumentosRoutes(app);
}
