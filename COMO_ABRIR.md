# NYC Office · protótipo 1 (v0.2: câmera, controle, atualização)

## Como abrir no Mac
1. Baixe o **Godot 4.8** (grátis) em https://godotengine.org/download/macos e arraste para Aplicativos.
2. Abra o Godot → **Importar** → escolha o arquivo `project.godot` desta pasta → **Importar e Editar**.
   (Na 1ª vez ele demora um pouco importando as imagens.)
3. Aperte **▶ (F5)** no canto superior direito para jogar.

## Como jogar
- Escolha qualquer pessoa do elenco no menu. Cada uma tem uma função e missões próprias.
- **Setas/WASD** andar · **Shift** correr · **E** ou **Espaço** interagir · **Esc** volta ao menu.
- **Câmera:** **Z** alterna entre o escritório inteiro e a câmera de perto (metade do escritório, acompanhando o personagem pelos cômodos). **+/−**, roda do mouse ou pinça no trackpad dão zoom. **Tab** esconde/mostra as missões. **H** mostra todos os controles.

## Controle (Xbox ou PlayStation, Bluetooth ou cabo)
É só conectar: o jogo reconhece sozinho e avisa na tela. Os botões são os mesmos nos dois controles.
| Botão Xbox | Botão PlayStation | O que faz |
|---|---|---|
| Analógico esquerdo ou direcional | Analógico esquerdo ou direcional | Andar (no analógico, quanto mais empurra, mais rápido) |
| A | ✕ | Interagir / confirmar no menu |
| B, LT, RT ou clicar o analógico esquerdo (L3) | ○, L2, R2 ou L3 | Correr (segurando) |
| X | □ | Trocar câmera: escritório inteiro ↔ de perto |
| Y | △ | Esconder/mostrar as missões |
| LB / RB | L1 / R1 | Afastar / aproximar o zoom |
| Analógico direito (cima/baixo) | Analógico direito | Zoom contínuo |
| Clicar o analógico direito (R3) | R3 | Trocar câmera |
| View | Share / Create / touchpad | Mostrar a lista de controles |
| Start / Menu ou botão Xbox | Options ou botão PS | Voltar ao menu |
No menu, escolha o personagem com o direcional e confirme com A/✕.

## Atualização
- No menu aparece a versão e o botão **🔄 Verificar atualização**. Ao abrir o jogo ele também procura sozinho.
- Se houver versão nova: "Deseja atualizar?" → **Sim, atualizar** → baixa → **Reiniciar agora**.
- As versões vêm das Releases do repositório do GitHub definido em `data/versao.json` (campo `repositorio`, "dono/nome"). O repositório precisa ser público para o jogo conseguir ver as Releases.
- Como funciona: o jogo baixa só o `nyc_office.pck` (o conteúdo do jogo) para a pasta do usuário e, ao abrir, `scripts/boot.gd` carrega ele por cima. Funciona igual no Mac e no Windows. Se um dia mudar a versão do Godot, a Release vem sem o .pck e o botão abre a página para baixar o jogo inteiro.

## Windows e Mac (build automático)
- `export_presets.cfg` tem as exportações **Windows** (.exe + .pck) e **macOS** (app universal Intel/Apple Silicon, assinatura ad-hoc).
- `.github/workflows/build.yml`: a cada push na branch `main` o GitHub gera `NYC_Office_Windows.zip`, `NYC_Office_Mac.zip` e `nyc_office.pck`, numera a versão (0.2.N) e publica em Releases. A raiz do repositório deve ser esta pasta.
- No Mac, a 1ª vez: clique com o botão direito no app → Abrir (não é assinado pela Apple).
- A seta amarela mostra aonde ir. Perto do alvo, aperte E.
- Perto de um colega (sem missão ali), aperte E para puxar conversa.
- Os colegas trabalham, vão à copa, ao bebedouro e ao banheiro sozinhos, falando as frases das fichas.
- O dia vai das 09:00 às 18:00 (8 minutos reais).

## Onde mexer
| O que | Arquivo |
|---|---|
| Funções, missões, posto e cores de cada um | `ferramentas/gera_dados.py` (gera `data/personagens.json`) ou direto no JSON |
| Lugares do escritório (coordenadas) | `PONTOS` no começo de `scripts/main.gd` |
| Como o personagem anda, fala e troca de pose | `scripts/pessoa.gd` |
| Sprites (288×384, sem fundo) | `assets/personagens/NN_NOME/poseK.png` |
| Cenário | `assets/cenarios/escritorio.jpg` |

## O que ainda não tem (próximos passos)
- Paredes e móveis não bloqueiam a passagem (dá para atravessar).
- As missões "NYC" só mostram um aviso: a cidade entra no protótipo 2.
- Sem som, sem salvar jogo.

## Testes automáticos
- `godot --headless --path . -s res://tests/teste.gd` joga o dia dos 13 personagens e confere se todas as missões fecham.
- `godot --headless --path . -s res://tests/teste_camera_controle.gd` confere câmera, zoom e os botões do controle.
- `godot --headless --path . -s res://tests/teste_atualizacao.gd -- <url do pck> baixar` e depois `-- x abrir` conferem o download e a carga da atualização.
