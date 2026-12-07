import { supabase, Game, Product } from "@/lib/supabase";
import Ticker from "@/components/Ticker";
import Hero from "@/components/Hero";
import Catalog from "@/components/Catalog";
import Footer from "@/components/Footer";

export const revalidate = 60; // atualiza a lista a cada 60s sem precisar rebuildar o site

const GAME_COLUMNS =
  "id,name,slug,store,cover_url,affiliate_url,original_price,current_price,lowest_ever,sold_out,active,created_at";

const PRODUCT_COLUMNS =
  "id,created_at,nome,slug,descricao,imagem,categoria,loja,link_afiliado,ativo";

async function getGames(): Promise<Game[]> {
  const { data, error } = await supabase
    .from("games")
    .select(GAME_COLUMNS)
    .eq("active", true)
    .order("created_at", { ascending: false });

  // Se a consulta falhar, lança o erro em vez de devolver lista vazia: assim o Next
  // mantém a última página válida em vez de publicar um catálogo vazio por 60s.
  if (error) {
    throw new Error(`Falha ao carregar jogos do Supabase: ${error.message}`);
  }

  return data as Game[];
}

async function getProducts(): Promise<Product[]> {
  const { data, error } = await supabase
    .from("produtos")
    .select(PRODUCT_COLUMNS)
    .eq("ativo", true)
    .order("created_at", { ascending: false });

  // produtos são secundários: se falharem, o catálogo de jogos continua no ar
  if (error) {
    console.error("Falha ao carregar produtos do Supabase:", error.message);
    return [];
  }

  return data as Product[];
}

export default async function Home() {
  // as duas consultas são independentes: rodam em paralelo
  const [games, products] = await Promise.all([getGames(), getProducts()]);

  return (
    <main>
      <Ticker games={games} />
      <Hero count={games.length} />
      <Catalog games={games} products={products} />
      <Footer />
    </main>
  );
}
