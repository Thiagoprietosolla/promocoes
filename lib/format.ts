// Intl.NumberFormat criado uma vez só (toLocaleString recriava o formatador a cada preço)
const priceFormatter = new Intl.NumberFormat("pt-BR", {
  minimumFractionDigits: 2,
  maximumFractionDigits: 2,
});

export function formatPrice(value: number) {
  return priceFormatter.format(value);
}
