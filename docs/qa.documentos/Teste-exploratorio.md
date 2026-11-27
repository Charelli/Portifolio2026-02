# Sessões de Teste Exploratório

**Abordagem:** SBTM (Session-Based Test Management). Cada sessão tem um charter, um tempo definido e um relatório.
**Formato do charter:** Explore (alvo) · Com (recursos) · Para descobrir (informação)

## Como usar este documento

1. Escolha um charter da lista (ou escreva o seu).
2. Reinicie a aplicação para começar com os dados originais.
3. Defina o tempo da sessão (sugestão: 30 minutos) e teste.
4. Preencha o relatório logo depois, enquanto está fresco.
5. Para cada defeito ou dúvida, abra um Issue (ou registre como observação).

## Charters planejados

| ID | Explore | Com | Para descobrir |
|---|---|---|---|
| SES-01 | Login, cadastro, carrinho, finalização de compra e logout (visão geral) | Usuária Ana, navegador Chrome, README | Se o caminho principal funciona e onde há comportamentos inesperados |
| SES-02 | Limite de estoque no carrinho | Mouse (estoque 5), Teclado (estoque 10), Monitor (estoque 0), Swagger | Se a quantidade total no carrinho nunca passa do estoque e se as mensagens de erro (422) fazem sentido |
| SES-03 | Sessão e logout | Chrome, botão Voltar, URLs diretas (`/carrinho`, `/pedido`) e Swagger com token | Se depois de sair é possível acessar páginas protegidas |
| SES-04 | Formulário de cadastro | Dados de nome, e-mail e senha nos limites (1/2/3 e 5/6/7 caracteres), e-mails com formatos variados | Como o sistema valida entradas e se as mensagens de erro orientam a pessoa usuária |
| SES-05 | Evolução do cliente para VIP | Bruno (R$ 280,00 gasto), `GET /api/users/me` | Se a regra de R$ 300,00 e o frete grátis a partir da compra seguinte se comportam como o README descreve |

---

## SES-01 — Visão geral do fluxo (rascunho com base no que já foi testado)

| Campo | Conteúdo |
|---|---|
| **Charter** | Explorar login, cadastro, carrinho, finalização de compra e logout com a usuária Ana, para descobrir comportamentos inesperados no caminho principal |
| **Data** | 26/11/2026 |
| **Duração** | 30 minutos |
| **Testador** | Lays |
| **Ambiente** | localhost:3030, Chrome, Windows |
| **Dados iniciais** | Aplicação reiniciada? sim |

### O que foi testado
- Cadastro com e-mail `mariana@invalido.co` (cenário de e-mail inválido)
- Login com credenciais incorretas
- Adição de produtos ao carrinho com estoque limitado
- Finalização de compra com cartão de crédito
- Logout

### Observações

| # | Observação | Classificação | Ação |
|---|---|---|---|
| 1 | O cadastro aceitou `mariana@invalido.co` e redirecionou para `/login?cadastro=ok` | Dúvida: o `.co` é um domínio real. A regra de validação de e-mail não está no README | Decidido seguir sem abrir Issue. Revisar se a regra for definida |
| 2 | O campo de senha não tem botão para mostrar/ocultar | Melhoria de usabilidade | Abrir Issue (`enhancement`, `usabilidade`, severidade baixa) |
| 3 | Pedido com "Cartão de crédito" confirmado sem pedir dados de cartão | Conforme o README (cartão só define o desconto) | Sem Issue |
| 4 | Mensagem "Estoque insuficiente... Disponível: 8" ao adicionar 2 unidades | Não confirmado como defeito: o carrinho pode já conter unidades | Reproduzir após reiniciar. Se o carrinho estiver vazio e 2 unidades forem recusadas, é bug |
| 5 | Após comprar todo o estoque, a vitrine mostrou "Sem estoque" em todos os produtos | Conforme o README | Sem Issue |
| 6 | Logout voltou para a vitrine (`/`) | Conforme o esperado | Sem Issue |

### Lições da sessão
- Sem reiniciar a aplicação, o estado fica "sujo" (estoque consumido, total gasto acumulado) e os resultados deixam de ser confiáveis. Reiniciar antes de cada cenário e registrar o estado inicial.


---

