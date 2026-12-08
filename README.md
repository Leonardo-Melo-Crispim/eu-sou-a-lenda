# Eu Sou a Lenda: Cimarron (Godot 4 — v3)

Protótipo jogável **Survival Horror 2D Top-Down** inspirado no romance *Eu Sou a Lenda*, de Richard Matheson.

## Como abrir e jogar no Godot 4
1. Extraia este arquivo `.zip` em uma pasta no seu computador.
2. Abra o **Godot Engine 4** (versão 4.2 ou superior).
3. Clique em **Importar (Import)**, selecione o arquivo `project.godot` dentro da pasta extraída e clique em **Importar e Editar**.
4. Pressione **F5** (ou clique no botão **Play** no canto superior direito) para iniciar o jogo.

## Controles
- **W, A, S, D** ou **Setas**: Movimentar Robert Neville
- **Shift**: Correr (consome vigor/estamina exibida no HUD)
- **E**: Coletar suprimentos, abrir/fechar portas, **reconstruir barricadas ou portas totalmente destruídas (2 Madeiras)** ou reparar barricadas danificadas (1 Madeira)
- **Espaço** ou **Clique Esquerdo**: Golpear com estaca de madeira
- **R** ou **Clique Direito**: Ativar **Poder Especial (Fúria Solar)** quando a barra estiver em 100% — golpes causam **Dano Triplo (3x)**, alcance ampliado e não gastam estacas por 8 segundos
- **Q**: Espalhar alho (onda de repulsão de 240px que afasta e atordoa infectados)
- **H**: Usar Soro Médico (restaura +35 de Vida; se usado com Vida cheia, aumenta **+15 de Vida Máxima**)
- **F**: Ligar / desligar lanterna

## Novidades desta Versão (v3)
- **Aumento de Vida Máxima (até 200 HP):**
  - Novo coletável **Tônico Vital** nas casas vizinhas e no saque diurno (`+25 Vida Máxima` e cura imediata).
  - Sobreviver a cada noite concede `+15 Vida Máxima` e `+20 Vida`.
  - Usar Soro Médico (`[H]`) com a vida cheia converte a dose em `+15 Vida Máxima`.
- **Reconstrução Total de Barricadas Destruídas:**
  - Quando uma barricada chega a `0%`, os destroços permanecem visíveis no local e o jogador pode interagir com **`[E]` (2 Madeiras)** para reconstruí-la completamente (`100%`).
- **Poder Especial — Fúria Solar (`[R]` ou `Clique Direito`):**
  - Carrega ao acertar/eliminar infectados, reparar defesas ou coletar tônicos.
  - Quando em `100%`, ativa 8 segundos de golpes com **Dano Triplo (3x)**, alcance aumentado, sem consumo de estacas e aura dourada.
