const wikiPages = [
  { file: "index.html", title: "Visão geral", terms: "resumo pilares offline jogo" },
  { file: "visao.html", title: "Visão e regras", terms: "sandbox single player rotas experiência loop design" },
  { file: "mundo.html", title: "Mundo e exploração", terms: "planeta bioma superfície caverna depósito seed procedural" },
  { file: "industria.html", title: "Indústria e espaço", terms: "fábrica mineração elementos trem nave carga combustível foguete" },
  { file: "vida.html", title: "Criaturas, NPCs e combate", terms: "fauna entidades jogador captura cidade chefe arma equipamento" },
  { file: "progresso.html", title: "Progressão", terms: "roadmap versões 0.1 0.121 0.122 0.123 0.124 0.125 0.126 0.127 0.128 0.129 0.130 0.131 0.132 fábrica remota cargueiro minério finito fundição veios sincronizados multicorpo planeta temperado nave industrial partida vazia catálogo companheiros fauna 1.0 timeline" },
  { file: "fechamento.html", title: "Escopo da 1.0", terms: "matriz audit gaps estado critérios estável" }
];

const search = document.querySelector("[data-wiki-search]");
const results = document.querySelector("[data-search-results]");

if (search && results) {
  const render = () => {
    const query = search.value.trim().toLocaleLowerCase("pt-BR");
    results.replaceChildren();
    if (!query) return;
    const matches = wikiPages.filter((page) => `${page.title} ${page.terms}`.toLocaleLowerCase("pt-BR").includes(query));
    if (!matches.length) {
      const empty = document.createElement("p");
      empty.textContent = "Nenhuma página encontrada.";
      results.append(empty);
      return;
    }
    for (const page of matches.slice(0, 5)) {
      const link = document.createElement("a");
      link.href = page.file;
      link.textContent = page.title;
      results.append(link);
    }
  };
  search.addEventListener("input", render);
  search.addEventListener("keydown", (event) => {
    if (event.key === "Escape") { search.value = ""; results.replaceChildren(); }
  });
  document.addEventListener("click", (event) => {
    if (!event.target.closest(".search")) results.replaceChildren();
  });
}

for (const link of document.querySelectorAll(".nav a")) {
  if (link.getAttribute("aria-current") === "page") link.setAttribute("aria-label", `${link.textContent.trim()}, página atual`);
}
