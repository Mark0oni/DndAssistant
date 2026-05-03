/**
 * Чистые функции конфигурации сервера (удобно покрывать unit-тестами).
 */

/**
 * @param {string | undefined} value
 * @returns {string[]}
 */
function parseCorsOrigins(value) {
  return String(value || '')
    .split(',')
    .map((s) => s.trim())
    .filter(Boolean);
}

/**
 * Имя файла для GET /docs/api/:file — только безопасные символы и суффикс .md
 * @param {string} filename
 * @returns {boolean}
 */
function isValidDocsApiMarkdownFilename(filename) {
  return /^[a-zA-Z0-9._-]+\.md$/.test(filename);
}

module.exports = {
  parseCorsOrigins,
  isValidDocsApiMarkdownFilename,
};
