# 🧪 Portfólio de QA — Testes na Loja PPP

> Modelagem de testes, cenários em Gherkin, testes manuais de Web e API e registro de bugs em uma aplicação de e-commerce.


> 🚧 **Status: em execução.** Este portfólio está sendo construído e atualizado aos poucos. A tabela de cobertura abaixo mostra exatamente o que já foi executado e o que ainda está em andamento.

---

## 👋 Sobre este projeto

A **Loja PPP** é uma aplicação de e-commerce (API REST + site Web) criada para estudo e prática de testes. Eu a usei como laboratório para aplicar, na prática, o que aprendo sobre qualidade de software: planejar, modelar, escrever cenários, executar, reportar bugs e documentar tudo.

> ℹ️ A aplicação base é um projeto de estudo. **O meu trabalho está nos testes e na documentação de qualidade** descritos abaixo.

### Por que eu testo do jeito que testo

Vim de mais de 12 anos em atendimento ao cliente e atuo como voluntária de QA na Lacrei Saúde. Isso me deu o hábito de olhar o software pelos olhos de quem usa: *onde a pessoa vai travar? o que ela espera que aconteça?* Esse olhar guia a priorização dos meus testes.

---

## 🗺️ Visão geral do que foi testado

| Funcionalidade | Web | API | Técnicas aplicadas | Artefatos |
|---|:---:|:---:|---|---|
| Cadastro | ✅ | ✅ | Partição de equivalência, AVL | `cadastro.feature` |
| Login | 🔄 | 🔄 | Partição de equivalência | `login-web.feature`, `login-api.feature` |
| Carrinho | ✅ | ✅ | Partição de equivalência, AVL (estoque) | `carrinho.feature` |
| Finalização de compra | ✅ | ✅ | Tabela de decisão (VIP × pagamento), AVL | `finalizacao-compra.feature` |
| Sessão exploratória (VADER, API) | — | 🔄 | Teste exploratório com charter | `sessao-exploratoria-vader.md` |

**Legenda:** ✅ executado · 🔄 escrito, execução em andamento · ⬜ não iniciado

---

## 🧠 Estratégia e modelagem de testes

Os planejamentos ficam na pasta [`docs/qa.documentos/`](./docs/qa.documentos):

- **Plano de testes:** [plano-de-testes.md](./docs/qa.documentos/plano-de-testes.md) — _em execução_
- **Sessão exploratória (VADER):** [sessao-exploratoria-vader.md](./docs/qa.documentos/sessao-exploratoria-vader.md) — _planejada, execução em andamento_
- **Partição de equivalência:** [modelagem-de-testes.md](./docs/qa.documentos/modelagem-de-testes.md)
- **Análise de valor limite (AVL):** [modelagem-de-testes.md](./docs/qa.documentos/modelagem-de-testes.md)
- **Tabela de decisão (desconto, frete e VIP):** [modelagem-de-testes.md](./docs/qa.documentos/modelagem-de-testes.md)
- **Priorização (risco, prioridade × severidade):** [plano-de-testes.md](./docs/qa.documentos/plano-de-testes.md), seções "Priorização por risco" e "Gestão de defeitos"

### Como eu pensei a cobertura

As regras de negócio da Loja PPP são ótimas para praticar modelagem:

| Regra de negócio | Técnica que usei | Caso que mais me chamou atenção |
|---|---|---|
| 10% de desconto no pagamento em dinheiro (não incide no frete) | Tabela de decisão | Desconto sobre o subtotal, nunca sobre o frete |
| Estoque limita a quantidade no carrinho (HTTP 422) | Partição + AVL | Exatamente o estoque, estoque + 1, estoque 0 |
| Frete grátis só para VIP (total gasto ≥ R$ 300) | AVL + tabela de decisão | Bruno está a R$ 20 de virar VIP e a compra que o torna VIP **ainda paga frete** |

---

## 📝 Cenários em Gherkin

Os cenários ficam na pasta de testes do repositório, separados por **Web** e **API**.

Exemplo do meu estilo de escrita:

```gherkin
# language: pt
Funcionalidade: Cadastro de cliente

  Cenário: Cadastro realizado com sucesso
    Dado que estou na página de cadastro
    Quando informo o nome "Lays Teste"
    E informo o e-mail único "lays.teste@email.com"
    E informo a senha "123456"
    E confirmo a senha "123456"
    E clico em "Cadastrar"
    Então devo ser redirecionada para a página de login
    E a mensagem "Cadastro realizado! Faça login para continuar." deve ser exibida
```

---

## 🐛 Bugs encontrados

Todos os bugs são registrados em [**GitHub Issues**](https://github.com/Charelli/Portifolio2026-02/issues).

| # | Título | Severidade | Prioridade | Status |
|---|---|---|---|---|
| _#1_ | _a preencher conforme os bugs forem registrados_ | — | — | — |

_Seção atualizada à medida que a execução avança. O destaque do bug mais relevante entra aqui assim que houver um._

---

## 🧭 Decisões que tomei

- **GitHub Issues em vez de Wiki** para bugs: ficam rastreáveis, com status e referências no mesmo lugar do código.
- **Modelagem de testes em pasta de documentos no próprio projeto:** edito no VS Code e subo tudo junto, mantendo o planejamento versionado ao lado dos testes.
- **Testes de Web e API em pastas separadas:** cada camada tem riscos e formas de execução diferentes.

---

## ▶️ Como executar os testes

**Testes manuais (Web):** suba a aplicação (veja abaixo), acesse `http://localhost:3030` e siga os cenários da pasta `testes-manuais\web`.

**Testes de API:** use o Swagger UI em `http://localhost:3030/api-docs` e siga os cenários da pasta `testes-manuais\api`.

> 💡 Dica de ambiente: o banco é em memória e **volta ao estado inicial a cada reinício**, então reinicie a aplicação para repetir os testes com os mesmos dados.

---

## 🚀 Aprendizados e próximos passos

- [ ] Automatizar os cenários da API (ex.: Postman/Newman)
- [ ] Automatizar fluxos da Web (ex.: Cypress + Cucumber)
- [ ] Executar os cenários de Login (Web e API) e registrar os resultados
- [ ] Executar a sessão exploratória VADER e transformar os achados em Issues
- [ ] Gerar relatório final de execução

**O que esse projeto me ensinou:** A IA ajuda a fazer um projeto tomar vida, mas só um olhar humano percebe as inconsistências e os detalhes que ficaram de fora. Este projeto serve como aprendizado: se fosse para colocar no ar, ele não seria funcional. Ainda há muitas camadas a executar e aprofundar.

---

<details>
<summary><strong>📦 Sobre a aplicação (instalação, dados de teste e API)</strong></summary>

## O que é a aplicação

Um e-commerce simples com **API REST** e **site Web**. Tecnologias: Node.js, Express 5, Mongoose e `mongodb-memory-server` (MongoDB em memória). Autenticação com JWT (Bearer, válido por 2 horas).

| Funcionalidade | Site Web | API |
|---|---|---|
| Login | `/login` | `POST /api/auth/login` |
| Cadastro | `/cadastro` | `POST /api/auth/register` |
| Carrinho | `/` e `/carrinho` | `GET/POST/PATCH/DELETE /api/cart...` |
| Finalização de compra | `/carrinho` → `/pedido` | `GET /api/checkout/summary` e `POST /api/checkout` |

> ⚠️ O banco é em memória: ao reiniciar, os dados voltam ao estado inicial.

## Instalação e execução

Pré-requisitos: **Node.js 18+** e **npm**.

```bash
git clone <url-deste-repositorio>
cd Portifolio2026-02
npm install
npm start        # ou: npm run dev
```

Porta padrão: **3030** (`PORT=4000 npm start` para mudar).

## Dados de teste

**Usuários** (senha de todos: `123456`)

| Nome | E-mail | Total gasto | VIP | Uso nos testes |
|---|---|---|---|---|
| Ana Silva | `ana@email.com` | R$ 0,00 | Não | Cliente novo, paga frete |
| Bruno Souza | `bruno@email.com` | R$ 280,00 | Não | Vira VIP na próxima compra |
| Carla Lima | `carla@email.com` | R$ 450,00 | Sim | Frete grátis |

**Produtos**

| Produto | Preço | Estoque | Uso nos testes |
|---|---|---|---|
| Teclado Mecânico | R$ 250,00 | 10 | Bastante estoque |
| Mouse Sem Fio | R$ 89,90 | 5 | Limite de estoque |
| Monitor 24" Full HD | R$ 899,00 | 0 | Sem estoque |

## Regras de negócio

1. **Desconto em dinheiro:** `cash` dá 10% sobre o subtotal (não sobre o frete). Cartão não tem desconto.
2. **Carrinho só com estoque:** a quantidade total não pode passar do estoque (HTTP **422**). O estoque é validado de novo e baixado ao finalizar.
3. **Frete grátis só para VIP:** frete fixo de R$ 20,00 para não VIP. Vira VIP quando o total gasto chega a **R$ 300,00**; a compra que atinge o valor ainda paga frete.

```
subtotal = Σ (preço × quantidade)
desconto = 10% do subtotal se cash; senão 0
frete    = 0 se já for VIP; senão R$ 20,00
total    = subtotal − desconto + frete
```

| Cliente | Carrinho | Pagamento | Subtotal | Desconto | Frete | Total |
|---|---|---|---|---|---|---|
| Ana | 1 Teclado | Dinheiro | 250,00 | 25,00 | 20,00 | **245,00** |
| Ana | 1 Teclado | Cartão | 250,00 | 0,00 | 20,00 | **270,00** |
| Carla (VIP) | 1 Teclado | Dinheiro | 250,00 | 25,00 | 0,00 | **225,00** |
| Bruno | 1 Mouse | Cartão | 89,90 | 0,00 | 20,00 | **109,90** → vira VIP |

## URLs importantes

| O quê | URL |
|---|---|
| Site Web | http://localhost:3030 |
| Login | http://localhost:3030/login |
| Cadastro | http://localhost:3030/cadastro |
| Carrinho e checkout | http://localhost:3030/carrinho |
| API (base) | http://localhost:3030/api |
| Health check | http://localhost:3030/api/health |
| Swagger UI | http://localhost:3030/api-docs |
| YAML da especificação | http://localhost:3030/api-docs/swagger.yaml |

## Endpoints

| Método | Rota | Auth | Descrição |
|---|---|---|---|
| POST | `/api/auth/register` | — | Cadastra um cliente |
| POST | `/api/auth/login` | — | Login, retorna JWT |
| GET | `/api/users/me` | Bearer | Total gasto e status VIP |
| GET | `/api/products` | — | Lista produtos |
| GET | `/api/products/{id}` | — | Detalha um produto |
| GET | `/api/cart` | Bearer | Mostra o carrinho |
| POST | `/api/cart/items` | Bearer | Adiciona produto (`productId`, `quantity`) |
| PATCH | `/api/cart/items/{productId}` | Bearer | Altera quantidade |
| DELETE | `/api/cart/items/{productId}` | Bearer | Remove produto |
| DELETE | `/api/cart` | Bearer | Esvazia o carrinho |
| GET | `/api/checkout/summary?paymentMethod=cash` | Bearer | Prévia do total |
| POST | `/api/checkout` | Bearer | Finaliza a compra (`cash` ou `credit_card`) |

Especificação completa: [docs/swagger.yaml](docs/swagger.yaml).

## Códigos de resposta

| Código | Quando acontece |
|---|---|
| 200 / 201 | Sucesso |
| 400 | Dados inválidos (campo obrigatório, quantidade, forma de pagamento, JSON malformado) |
| 401 | Token ausente/inválido ou e-mail/senha incorretos |
| 404 | Produto ou item do carrinho não encontrado |
| 409 | E-mail já cadastrado |
| 422 | Regra de negócio violada (sem estoque, estoque insuficiente, carrinho vazio) |

</details>