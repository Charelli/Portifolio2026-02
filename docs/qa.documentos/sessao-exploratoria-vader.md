# Sessão Exploratória: Heurística VADER (Loja PPP)

## O que é o VADER

VADER é uma mnemônica/heurística para teste exploratório de APIs, cobrindo cinco dimensões: **V**erbs, **A**uthorization, **D**ata, **E**rrors e **R**esponsiveness. Diferente dos casos de teste documentados em Gherkin (que validam comportamentos já esperados e especificados), esta sessão tem como objetivo investigar comportamentos **não previstos** durante o desenho formal dos casos de teste.

Referência: [VADER: Heurística para teste de API na prática, Maximiliano Alves](https://maximilianoalves.medium.com/vader-heuristica-para-teste-de-api-na-pratica-fcf78c6acec)

---

## Charter

**Missão:** Explorar o comportamento da API da Loja PPP frente a verbos HTTP não previstos, falhas de autorização não cobertas nos casos formais, dados malformados ou fora do domínio esperado (principalmente quantidades e formas de pagamento), consistência das mensagens de erro entre endpoints e o comportamento sob requisições repetidas ou simultâneas na finalização de compra, a fim de descobrir riscos e comportamentos não cobertos pelos casos de teste formais nem descritos no Swagger.

**Área de foco:** Todos os endpoints da API (`/auth/register`, `/auth/login`, `/users/me`, `/products`, `/cart`, `/checkout/summary`, `/checkout`), com ênfase em `/cart/items` e `/checkout` pelo impacto financeiro e pelo controle de estoque.

**Timebox sugerido:** 60 minutos (sessão única), podendo ser dividida em blocos de ~12 minutos por dimensão do VADER caso necessário.

**Ferramentas:** Postman / Swagger UI, um usuário de teste com token válido (ex.: Ana) e requisições sem autenticação.

**Preparação:** reiniciar a aplicação para começar com os dados de teste originais e anotar o estado inicial (estoque dos produtos e total gasto dos usuários).

---

## Roteiro por dimensão

### V: Verbs (Verbos)

| O que investigar | Resultado esperado |
|---|---|
| Enviar `PUT`, `PATCH` ou `DELETE` em paths que só aceitam outros verbos (ex.: `PUT /api/cart`, `DELETE /api/checkout`, `PATCH /api/products/{id}`) | Erro tratado (404 ou 405), nunca `200`, e sem derrubar o servidor |
| Enviar `GET /api/auth/register` e `GET /api/auth/login` (verbo trocado) | Erro tratado, não `200` |
| Enviar `POST /api/checkout/summary` (a prévia só aceita `GET`) | Erro tratado |
| Confirmar que `GET /api/checkout/summary` não tem efeito colateral: chamar várias vezes e conferir carrinho, estoque e total gasto | Nenhum dado deve ser alterado pela prévia |

> Nota: em aplicações Express, rota/verbo não mapeado costuma devolver `404`, não `405`. Documentar o que de fato acontecer e avaliar se é consistente em todos os endpoints.

### A: Authorization (Autorização)

| O que investigar | Resultado esperado |
|---|---|
| Token JWT com payload alterado manualmente (assinatura inválida) | `401`, nunca acesso concedido |
| Token válido com a **mesma assinatura** mas cabeçalho `alg` alterado (ex.: `none`) | `401` |
| Header `Authorization` ausente vs. presente mas vazio vs. formato errado (`Authorization: Token abc` em vez de `Bearer`) | Todos `401`, sem diferença de comportamento entre as variações |
| Usar o token de um cliente (Ana) e conferir se o carrinho e os dados retornados são só dela, não de outro cliente | Dados isolados por cliente |
| Fazer login com Ana, esvaziar/alterar o carrinho e conferir se o carrinho de Bruno não é afetado | Carrinhos independentes |
| Token expirado (após 2 horas) | `401`; se não for viável esperar, registrar como não testado |
| Verificar se o token aparece em algum lugar exposto (query string, corpo de resposta de erro) | Token nunca deve vazar fora do header e da resposta de login |

### D: Data (Dados)

| O que investigar | Resultado esperado |
|---|---|
| `quantity` como string (`"dois"`), decimal (`1.5`), `0`, negativo (`-1`) e muito grande (`999999`) em `POST /cart/items` e `PATCH /cart/items/{productId}` | `400` para valor inválido e `422` para acima do estoque; nunca aceitação silenciosa |
| `productId` inexistente, em formato inválido (`abc`) e vazio | `404` ou `400` claro, nunca `500` |
| Produto sem estoque (Monitor): adicionar via API e via `PATCH` | `422` |
| Adicionar o mesmo produto duas vezes: a quantidade soma e respeita o estoque? | Soma e `422` ao passar do estoque |
| `paymentMethod` inválido, vazio, ausente e em maiúsculas (`"CASH"`) em `/checkout` e `/checkout/summary` | `400`, mensagem clara |
| Payload de cadastro com campos extras (ex.: `isVip: true`, `totalSpent: 500`) | Campos extras ignorados; o cliente **não** pode nascer VIP |
| Cadastro com e-mail já existente em caixa diferente (`ANA@email.com`) | Definir se trata como duplicado (`409`); documentar o que acontecer |
| Cadastro com senha muito curta, vazia ou muito longa; e-mail sem `@` | `400` coerente com os demais casos de campo inválido |
| `Content-Type: text/plain` ou `application/xml` no lugar de `application/json` | Erro tratado, sem crash |
| Corpo vazio `{}` em endpoints que exigem campos | `400` consistente |
| Finalizar compra com carrinho vazio | `422` |

### E: Errors (Erros)

| O que investigar | Resultado esperado |
|---|---|
| Comparar o formato do corpo de erro entre todos os endpoints (mesma estrutura de mensagem em `400`, `401`, `404`, `409` e `422`?) | Formato uniforme em toda a API |
| Verificar se as mensagens são específicas o bastante (ex.: "e-mail é obrigatório" vs. "requisição inválida") | Mensagens específicas por campo, quando possível |
| Enviar JSON malformado (chave sem aspas, vírgula sobrando) | `400`, nunca `500` com stack trace exposto |
| Conferir se algum erro vaza informação interna (caminho de arquivo, stack, detalhe do banco) | Nenhuma informação interna na resposta |
| Comparar a mensagem de login com e-mail inexistente vs. senha errada | Mensagens iguais, para não revelar quais e-mails existem |

### R: Responsiveness (Capacidade de resposta)

| O que investigar | Resultado esperado |
|---|---|
| Disparar duas finalizações de compra quase simultâneas com o mesmo carrinho (ex.: duplo clique na Web ou duas chamadas rápidas de `POST /checkout`) | Apenas **uma** compra concluída; sem duplicar pedido nem cobrar duas vezes |
| Duas compras concorrentes disputando o **último item** em estoque (ex.: duas clientes, estoque 1 do Mouse após ajustes) | Uma finaliza e a outra recebe `422`; o estoque **nunca fica negativo** |
| Compra que faz o cliente atingir R$ 300,00 de total gasto, repetida em sequência rápida (Bruno) | A segunda compra só ganha frete grátis se a primeira já tiver consolidado o status VIP; sem inconsistência entre `users/me` e o frete cobrado |
| Medir o tempo de resposta dos endpoints principais em uso normal | Resposta rápida e estável; documentar a ordem de grandeza |
| Enviar várias requisições seguidas em `/cart/items` | Sem degradação perceptível nem comportamento errático |

---

## Registro de achados

Durante a sessão, registrar cada achado com: dimensão do VADER, passos para reproduzir, resultado observado vs. esperado e severidade percebida. Achados que forem bugs viram **Issues no GitHub** e referenciam este documento.

| # | Dimensão | Achado | Severidade | Status |
|---|---|---|---|---|
| _preencher durante a sessão_ | | | | |

## Notas gerais da sessão

_Espaço para observações livres, dúvidas levantadas durante a exploração e ideias de casos de teste formais a incorporar posteriormente aos arquivos `.feature`._

| Informação | Valor |
|---|---|
| Data e hora | _preencher_ |
| Duração real | _preencher_ |
| Versão/commit testado | _preencher_ |
| Ambiente | `localhost:3030`, banco reiniciado antes da sessão |
