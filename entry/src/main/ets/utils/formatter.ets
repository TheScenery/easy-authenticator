export const formatCode = (code: string): string => {
  if (code.length === 6) {
    return `${code.substring(0, 3)} ${code.substring(3)}`;
  }
  if (code.length === 8) {
    return `${code.substring(0, 4)} ${code.substring(4)}`;
  }
  return code;
}
