const clients = new Map();
let controlLock = null;
let stageAlert = null;
export function getPresenceState() {
    const byOp = new Map();
    for (const entry of clients.values()) {
        const key = `${entry.operatorId}:${entry.usuario}:${entry.clientType}`;
        if (!byOp.has(key)) {
            byOp.set(key, {
                operatorId: entry.operatorId,
                usuario: entry.usuario,
                nome: entry.nome,
                permissao: entry.permissao,
                clientType: entry.clientType,
                connectedAt: entry.connectedAt,
            });
        }
    }
    return {
        operators: Array.from(byOp.values()),
        lock: controlLock,
        stageAlert,
    };
}
export function broadcastPresenceChanged() {
    broadcastRealtimeEvent('presence_changed', getPresenceState());
}
export function registerRealtimeClient(socket, clientType = 'mobile', operator) {
    const entry = {
        clientType,
        operatorId: Number(operator?.id || 0),
        usuario: (operator?.usuario || 'painel').trim(),
        nome: (operator?.nome || 'Painel LAN').trim(),
        permissao: (operator?.permissao || 'OPERADOR').trim(),
        connectedAt: new Date().toISOString(),
    };
    clients.set(socket, entry);
    broadcastPresenceChanged();
    const onRemove = () => {
        const existed = clients.delete(socket);
        if (!existed)
            return;
        if (controlLock && controlLock.lockedById === entry.operatorId && entry.operatorId > 0) {
            const stillConnected = Array.from(clients.values()).some((c) => c.operatorId === entry.operatorId);
            if (!stillConnected) {
                controlLock = null;
            }
        }
        broadcastPresenceChanged();
    };
    socket.on('close', onRemove);
    socket.on('error', onRemove);
}
export function isControlLockedByAnother(operatorId) {
    if (!controlLock)
        return null;
    if (controlLock.lockedById === operatorId)
        return null;
    return controlLock;
}
export function setControlLock(operator, locked, force = false) {
    const isAdmin = operator.permissao.toUpperCase().includes('ADMIN');
    if (locked) {
        if (controlLock && controlLock.lockedById !== operator.id && !force && !isAdmin) {
            return {
                ok: false,
                error: `Controle exclusivo ativo com ${controlLock.nome} (${controlLock.usuario}).`,
                lock: controlLock,
            };
        }
        controlLock = {
            lockedById: operator.id,
            usuario: operator.usuario,
            nome: operator.nome,
            lockedAt: new Date().toISOString(),
        };
    }
    else {
        if (controlLock && controlLock.lockedById !== operator.id && !force && !isAdmin) {
            return {
                ok: false,
                error: `Somente ${controlLock.nome} ou um ADMIN pode liberar o bloqueio de cabine.`,
                lock: controlLock,
            };
        }
        controlLock = null;
    }
    broadcastPresenceChanged();
    return { ok: true, lock: controlLock };
}
export function setStageAlert(text, author) {
    const clean = (text || '').trim().slice(0, 220);
    if (!clean) {
        stageAlert = null;
    }
    else {
        stageAlert = {
            text: clean,
            author: (author || 'Cabine').trim().slice(0, 60),
            updatedAt: new Date().toISOString(),
        };
    }
    broadcastRealtimeEvent('stage_alert', stageAlert);
    broadcastPresenceChanged();
    return stageAlert;
}
export function broadcastRealtimeEvent(type, payload) {
    const message = JSON.stringify({
        type,
        timestamp: new Date().toISOString(),
        payload: payload ?? null,
    });
    for (const client of clients.keys()) {
        if (client.readyState === 1) {
            try {
                client.send(message);
            }
            catch {
                clients.delete(client);
            }
        }
    }
}
export function getRealtimeClientCount() {
    return clients.size;
}
export function getRealtimeClientCounts() {
    let mobile = 0;
    let web = 0;
    for (const entry of clients.values()) {
        if (entry.clientType === 'web')
            web += 1;
        else
            mobile += 1;
    }
    return { total: clients.size, mobile, web };
}
export function disconnectRealtimeClientsByType(clientType) {
    let closed = 0;
    for (const [client, entry] of clients.entries()) {
        if (entry.clientType === clientType) {
            clients.delete(client);
            closed += 1;
            try {
                client.close?.(4408, 'Web server stopped');
            }
            catch {
                // ignore close errors
            }
        }
    }
    return closed;
}
export function disconnectAllRealtimeClients() {
    for (const client of clients.keys()) {
        clients.delete(client);
        try {
            client.close?.(1001, 'Server shutting down');
        }
        catch {
            // ignore close errors
        }
    }
}
