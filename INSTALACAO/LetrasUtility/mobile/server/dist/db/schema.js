import { fbQueryOne } from './firebird.js';
const existentes = new Set();
/**
 * Bancos de versoes antigas do desktop ainda nao tem as colunas novas (quem cria e o desktop, ao
 * atualizar). So a resposta positiva fica guardada: a coluna pode aparecer com o servidor aberto.
 */
export async function colunaExiste(tabela, coluna) {
    const chave = `${tabela}.${coluna}`;
    if (existentes.has(chave))
        return true;
    const row = await fbQueryOne('SELECT COUNT(*) AS QTD FROM RDB$RELATION_FIELDS WHERE RDB$RELATION_NAME = ? AND RDB$FIELD_NAME = ?', [tabela, coluna]);
    const existe = Number(row?.QTD || 0) > 0;
    if (existe)
        existentes.add(chave);
    return existe;
}
