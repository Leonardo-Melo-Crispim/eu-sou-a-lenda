# Eu Sou a Lenda: Cimarron (Godot 4 — v3.0 Web / GitHub Pages)

Protótipo jogável **Survival Horror 2D Top-Down** inspirado no romance *Eu Sou a Lenda*, de Richard Matheson (1954).

## Como abrir e jogar no Godot 4
1. Extraia este arquivo `.zip` em uma pasta no seu computador.
2. Abra o **Godot Engine 4** (versão 4.2 ou superior).
3. Clique em **Importar (Import)**, selecione o arquivo `project.godot` dentro da pasta extraída e clique em **Importar e Editar**.
4. Pressione **F5** (ou clique no botão **Play** no canto superior direito) para iniciar o jogo.

## Como publicar e rodar no GitHub Pages
Este projeto já inclui o arquivo `export_presets.cfg` configurado para exportação **Web (Single-Threaded)** na pasta `docs/` e correções de carregamento de sprites/áudio para navegadores:
1. No Godot 4, acesse **Projeto > Exportar...**, selecione o preset **Web** e clique em **Exportar Projeto** (será gerado `docs/index.html` e os arquivos `.js`, `.wasm` e `.pck`).
2. Envie as alterações para o GitHub:
   ```bash
   git add .
   git commit -m "Adiciona build Web para GitHub Pages"
   git push origin main
   ```
3. No GitHub, abra **Settings > Pages**, selecione **Deploy from a branch**, escolha a branch **`main`** e a pasta **`/docs`**, e clique em **Save**.

## Controles
- **W, A, S, D** ou **Setas**: Movimentar Robert Neville
- **Shift**: Correr (consome vigor/estamina exibida no HUD)
- **E**: Coletar suprimentos, abrir/fechar portas, **reconstruir barricadas ou portas totalmente destruídas (2 Madeiras)** ou reparar barricadas danificadas (1 Madeira)
- **Espaço** ou **Clique Esquerdo**: Golpear com estaca de madeira (clique mira na direção do cursor)
- **R** ou **Clique Direito**: Ativar **Poder Especial (Fúria Solar)** quando a barra estiver em 100% — golpes causam **Dano Triplo (3x)**, alcance ampliado e não gastam estacas por 8 segundos
- **Q**: Espalhar alho (onda de repulsão de 240px que afasta e atordoa infectados)
- **H**: Usar Soro Médico (restaura +35 de Vida; se usado com Vida cheia, aumenta **+15 de Vida Máxima**)
- **F**: Ligar / desligar lanterna
