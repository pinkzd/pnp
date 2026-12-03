
/* ==============================
   FOTOGRAFIAS E ELOGIOS
============================== */

const fotografias = [

    {
        imagem: "Fotos/1.jpeg",
        titulo: "Shakira pov",
        elogio: "Amo tanto você vestida de anos 2000 (Atenção para a foto perfeita que eu tirei)"
    },

    {
        imagem: "Fotos/2.jpeg",
        titulo: "Flora",
        elogio: "Suas fotos de criança sempre me lembram que eu terei a filha mais bonita do mundo, amo seu sorriso nessa foto"
    },

    {
        imagem: "Fotos/3.jpeg",
        titulo: "Combinação",
        elogio: "Acho tão linda essa foto, você combinado a cor da maquiagem com a cor da blusa, além da maquiagem exótica."
    },

    {
        imagem: "Fotos/4.jpeg",
        titulo: "Careta",
        elogio: "Acho perfeito como até nas fotos aleatórias você fica com uma beleza chamativa."
    },

    {
        imagem: "Fotos/5.jpeg",
        titulo: "Neném",
        elogio: "Modelo desde que nasceu, como pode considerar que já foi feia?."
    },

      {
        imagem: "Fotos/6.jpeg",
        titulo: "Maquiagem",
        elogio: "Foi a primeira maquiagem sua que eu escolhi, mas qualquer coisa fica linda em você."
    },

      {
        imagem: "Fotos/7.jpeg",
        titulo: "Batman pov",
        elogio: "Você com o óculos do Batman, você estava maravilhosa esse dia (como sempre)."
    },

      {
        imagem: "Fotos/8.jpeg",
        titulo: "Casados",
        elogio: "Você tinha acabado de acordar depois de uma noite de cachaçada, e continuava tão linda."
    },

      {
        imagem: "Fotos/9.jpeg",
        titulo: "Coroa pov",
        elogio: "Você no seu aniversário se sentindo uma rainha, mal sabia que esse cidadão que te escreve a vê como Deusa."
    },
      {
        imagem: "Fotos/10.jpeg",
        titulo: "Cravinhos",
        elogio: "Meu Deus! Como uma mulher fica tão linda com uma gosma preta na cara e um coque improvisado?."
    },
      {
        imagem: "Fotos/11.jpeg",
        titulo: "Flores",
        elogio: "Você sabe que mando flores só para ver esse seu sorriso lindo, né?."
    },
      {
        imagem: "Fotos/13.jpeg",
        titulo: "Mãe de pet",
        elogio: "Seu sorriso estava tão grande que seus olhinhos fecharam, amo essas fotos espontâneas."
    },
      {
        imagem: "Fotos/15.jpeg",
        titulo: "Nhac",
        elogio: "Mais um dos motivos que me faz mandar flores com um sorriso no rosto, amo as fotos que recebo depois, admiro tanto sua beleza."
    },
      {
        imagem: "Fotos/16.jpeg",
        titulo: ":[)",
        elogio: "Mais uma de buque e sorrisão, porque eu amo seu sorriso de felicidade."
    },
      {
        imagem: "Fotos/17.jpeg",
        titulo: "zzz",
        elogio: "Meu nenémzinho tirando sonequinha, que coisinha mais linda, vontade de morder e beijar toda."
    },
      {
        imagem: "Fotos/18.jpeg",
        titulo: "Lala dôdá",
        elogio: "Essa você está explodindo de beleza interna e externa, acho tão lindo o seu jeito com o Pedro maluco."
    },
      {
        imagem: "Fotos/19.jpeg",
        titulo: "Rainha Balé",
        elogio: "Seus olhos, nossa roupa combinando, seu sorriso, tudo nessa foto me deixa fraquinho por você."
    },
  {
        imagem: "Fotos/20.jpeg",
        titulo: "Povzinho",
        elogio: "Amo seus olhinhos brilhando nessa foto, acho a coisa mais fofa do mundo você querendo rir e não podendo porquê está de boca cheia."
    },
      {
        imagem: "Fotos/21.jpeg",
        titulo: "Surreal",
        elogio: "Seu corpo está tão lindo nessa foto, seu corpo é perfeito, em todas as fases."
    },
      {
        imagem: "Fotos/22.jpeg",
        titulo: "Bocão",
        elogio: "Amo sua maquiagem desse dia, confesso que sinto falta de te ver mais exótica."
    },
      {
        imagem: "Fotos/23.jpeg",
        titulo: "Mulherona pov",
        elogio: "Esse dia você estava uma mulherona da porra, pqp, babo só de lembrar."
    },
      {
        imagem: "Fotos/24.jpeg",
        titulo: "Meu bem",
        elogio: "Meu bem fica tão linda fazendo o bem."
    },




];


/* ==============================
   ELEMENTOS
============================== */

const galeria = document.getElementById("fotos");
const botaoComecar = document.getElementById("comecar");


/* ==============================
   CRIAR GALERIA
============================== */

function criarGaleria() {

    fotografias.forEach((foto, indice) => {

        const item = document.createElement("article");

        item.className = "foto-item";

        item.innerHTML = `
            <div class="moldura">

                <img
                    src="${foto.imagem}"
                    alt="${foto.titulo}"
                    loading="lazy"
                >

                <div class="legenda">
                    <h3>${foto.titulo}</h3>

                    <p>
                        ${foto.elogio}
                    </p>
                </div>

            </div>
        `;

        item.addEventListener("click", () => {
            abrirFoto(indice);
        });

        galeria.appendChild(item);

    });

}


/* ==============================
   ABRIR FOTOGRAFIA
============================== */

function abrirFoto(indice) {

    const foto = fotografias[indice];

    const modal = document.getElementById("modalFoto");

    document.getElementById("imagemModal").src = foto.imagem;
    document.getElementById("imagemModal").alt = foto.titulo;

    document.getElementById("tituloModal").textContent = foto.titulo;

    document.getElementById("textoModal").textContent = foto.elogio;

    modal.classList.add("aberto");

    document.body.style.overflow = "hidden";

}


/* ==============================
   FECHAR MODAL
============================== */

function fecharFoto() {

    const modal = document.getElementById("modalFoto");

    modal.classList.remove("aberto");

    document.body.style.overflow = "";

}

document.getElementById("fecharFoto").addEventListener("click", fecharFoto);

document.getElementById("modalFoto").addEventListener("click", (event) => {

    if (event.target.id === "modalFoto") {
        fecharFoto();
    }

});

document.addEventListener("keydown", (event) => {

    if (event.key === "Escape") {
        fecharFoto();
    }

});


/* ==============================
   ANIMAÇÃO AO ROLAR A PÁGINA
============================== */

const observador = new IntersectionObserver((entradas) => {

    entradas.forEach((entrada) => {

        if (entrada.isIntersecting) {

            entrada.target.classList.add("visivel");

            observador.unobserve(entrada.target);

        }

    });

}, {
    threshold: 0.15
});


/* ==============================
   BOTÃO DA CAPA
============================== */

const secaoGaleria = document.getElementById("galeria");

botaoComecar.addEventListener("click", () => {

    if (!secaoGaleria) return;

    secaoGaleria.scrollIntoView({
        behavior: "smooth",
        block: "start"
    });

});


/* ==============================
   INICIALIZAÇÃO
============================== */

criarGaleria();

document.querySelectorAll(".foto-item").forEach((item) => {

    observador.observe(item);

});
