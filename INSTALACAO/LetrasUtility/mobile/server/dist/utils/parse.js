export function parseIntClamped(val, fallback, min, max) {
    const n = Number(val);
    if (!Number.isFinite(n))
        return fallback;
    const intVal = Math.trunc(n);
    return Math.max(min, Math.min(max, intVal));
}
export function parsePositiveInt(val) {
    const n = Number(val);
    if (!Number.isFinite(n))
        return null;
    const intVal = Math.trunc(n);
    return intVal > 0 ? intVal : null;
}
export function parseFloatClamped(val, fallback, min, max) {
    const n = Number(val);
    if (!Number.isFinite(n))
        return fallback;
    return Math.max(min, Math.min(max, n));
}
