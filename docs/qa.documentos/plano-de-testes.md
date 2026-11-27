# Plano de Testes: Loja PPP

| | |
|---|---|
| **Projeto** | Loja PPP (API REST + site Web de e-commerce) |
| **Autora** | Lays |
| **Versão** | 1.0 |
| **Data** | 26/11/26 |
| **Status** | Em execução |

---

## 1. Objetivo

Definir a estratégia, o escopo, os recursos e os critérios para validar as quatro funcionalidades da Loja PPP (Login, Cadastro, Carrinho e Finalização de Compra) nas camadas **Web** e **API**, com foco nas regras de negócio de desconto, estoque e frete/VIP.

## 2. Escopo

### Dentro do escopo

| Funcionalidade | Web | API |
|---|:---:|:---:|
| Cadastro (`/cadastro`, `POST /api/auth/register`) | ✅ | ✅ |
| Login (`/login`, `POST /api/auth/login`) | ✅ | ✅ |
| Carrinho (`/`, `/carrinho`, `/api/cart...`) | ✅ | ✅ |
| Finalização de compra (`/pedido`, `/api/checkout...`) | ✅ | ✅ |
| Consulta de produtos e dados do cliente (`/api/products`, `/api/users/me`) | — | ✅ |

### Fora do escopo

- Testes de carga, estresse e desempenho em escala
- Compatibilidade entre navegadores e dispositivos (será testado em um navegador, chrome)
- Acessibilidade e usabilidade formal
- Infraestrutura e código-fonte (testes de caixa-branca)

## 3. Itens a testar e regras de negócio

| ID | Regra de negócio | Onde é validada |
|---|---|---|
| RN-01 | Pagamento em dinheiro (`cash`) tem 10% de desconto sobre o subtotal, sem incidir no frete. Cartão não tem desconto. | Checkout |
| RN-02 | Só entra no carrinho produto com estoque. A quantidade total não pode passar do estoque (422). O estoque é revalidado e baixado ao finalizar. | Carrinho e Checkout |
| RN-03 | Frete fixo de R$ 20,00 para não VIP. VIP tem frete grátis. | Checkout |
| RN-04 | Cliente vira VIP quando o total gasto chega a R$ 300,00. A compra que atinge o valor ainda paga frete. | Checkout |
| RN-05 | E-mail é único no cadastro (409 se já existir). | Cadastro |
| RN-06 | Rotas protegidas exigem token Bearer válido (JWT de 2 horas). | API |

## 4. Estratégia de testes

### 4.1 Níveis e tipos de teste

| Tipo | Como será feito | Camada |
|---|---|---|
| **Funcional (roteirizado)** | Cenários em Gherkin (`.feature`), executados manualmente | Web e API |
| **Exploratório** | Sessão com charter e heurística **VADER** (ver `sessao-exploratoria-vader.md`) | API |
| **Regressão** | Reexecução dos cenários após correção de bugs | Web e API |
| **Smoke** | Fluxo mínimo: login, adicionar ao carrinho e finalizar compra | Web e API |

### 4.2 Técnicas de modelagem

| Técnica | Aplicação na Loja PPP |
|---|---|
| **Partição de equivalência** | Campos de cadastro e login (e-mail válido/inválido, senha válida/vazia), formas de pagamento (`cash`, `credit_card`, inválida) |
| **Análise de valor limite (AVL)** | Quantidade no carrinho em relação ao estoque (0, estoque, estoque + 1); total gasto em relação a R$ 300,00 (299,99, 300,00, 300,01) |
| **Tabela de decisão** | Combinação de tipo de cliente (VIP ou não) × forma de pagamento × cálculo de desconto e frete |
| **Teste exploratório** | Comportamentos não previstos nos cenários formais |

### 4.3 Priorização por risco

| Risco | Impacto | Probabilidade | Prioridade de teste |
|---|---|---|---|
| Cálculo incorreto do total (desconto, frete, VIP) | Alto (financeiro) | Média | **Alta** |
| Venda acima do estoque disponível | Alto | Média | **Alta** |
| Acesso a rotas protegidas sem autenticação | Alto | Baixa | **Alta** |
| Cadastro duplicado com o mesmo e-mail | Médio | Baixa | Média |
| Mensagens de erro inconsistentes entre Web e API | Baixo | Média | Baixa |

> Os níveis de impacto e probabilidade são minha avaliação inicial e podem ser revistos conforme os testes avançam.

## 5. Ambiente e ferramentas

| Item | Detalhe |
|---|---|
| Aplicação | Loja PPP rodando localmente em `http://localhost:3030` (Node.js 18+) |
| Banco de dados | MongoDB em memória: **reinicia com os dados de teste a cada subida** |
| Navegador |Chrome|
| API | Swagger UI (`/api-docs`) e/ou Postman |
| Documentação dos casos | Arquivos `.feature` (Gherkin) |
| Registro de bugs | GitHub Issues |
| Versionamento | Git/GitHub |

## 6. Dados de teste

| Usuário | E-mail | Senha | Total gasto | VIP | Uso |
|---|---|---|---|---|---|
| Ana Silva | `ana@email.com` | `123456` | R$ 0,00 | Não | Cliente novo, paga frete |
| Bruno Souza | `bruno@email.com` | `123456` | R$ 280,00 | Não | Vira VIP na próxima compra (limite) |
| Carla Lima | `carla@email.com` | `123456` | R$ 450,00 | Sim | Frete grátis |

| Produto | Preço | Estoque | Uso |
|---|---|---|---|
| Teclado Mecânico | R$ 250,00 | 10 | Estoque confortável |
| Mouse Sem Fio | R$ 89,90 | 5 | Limite de estoque |
| Monitor 24" Full HD | R$ 899,00 | 0 | Produto sem estoque |

> **Atenção:** como o banco é em memória, uma compra feita altera estoque e total gasto. **Reinicie a aplicação antes de repetir um cenário** que dependa do estado inicial.

## 7. Critérios

### Entrada (para começar a executar)
- Aplicação sobe sem erros e o health check (`/api/health`) responde
- Cenários `.feature` escritos e revisados
- Dados de teste conferidos (usuários e produtos do seed)

### Saída (para considerar a rodada concluída)
- 100% dos cenários de prioridade alta executados
- Pelo menos 90% dos demais cenários executados
- Nenhum bug de severidade **crítica** ou **alta** em aberto sem decisão registrada
- Bugs encontrados registrados nas Issues com evidência

### Suspensão e retomada
- **Suspender** se a aplicação não subir, se o login falhar para todos os usuários ou se um bug bloqueante impedir os fluxos principais.
- **Retomar** após a correção ou o reinício do ambiente.

## 8. Gestão de defeitos

- Todo bug vira uma **Issue no GitHub**, com título claro, passos para reproduzir, resultado esperado × obtido, evidência (print ou resposta da API) e labels.
- **Severidade** (impacto técnico) e **prioridade** (urgência de correção) são registradas separadamente.

| Severidade | Critério |
|---|---|
| Crítica | Impede o uso do sistema ou causa erro financeiro grave |
| Alta | Quebra uma regra de negócio principal, sem contorno |
| Média | Falha com contorno possível |
| Baixa | Problema cosmético ou de texto |

## 9. Entregáveis

| Entregável | Local |
|---|---|
| Plano de testes | `docs/plano-de-testes.md` |
| Modelagem de testes (partição, AVL, tabela de decisão) | `docs/` |
| Cenários Gherkin (Web e API) | `testes-manuais\api` e `testes-manuais\web` |
| Sessão exploratória | `docs/sessao-exploratoria-vader.md` |
| Bugs | GitHub Issues |
| Relatório final de execução | _a definir_ |


## 10. Cronograma

| Atividade | Período |
|---|---|
| Modelagem dos testes | _preencher_ |
| Escrita e execução dos cenários | _preencher_ |
| Sessão exploratória | _preencher_ |
| Registro de bugs e reteste | _preencher_ |
| Relatório final | _preencher_ |

## 11. Riscos do projeto de testes

| Risco | Mitigação |
|---|---|
| Banco em memória reseta e perde o estado | Reiniciar a aplicação antes de cada cenário dependente de dados e registrar o estado inicial |
| Especificação limitada ao README e ao Swagger | Registrar suposições e confirmar comportamentos duvidosos antes de abrir bug |
| Testes só manuais | Listar a automação como próximo passo (Postman/Newman, Cypress) |

## 12. Premissas e suposições

- O Swagger (`docs/swagger.yaml`) e o README são a fonte da verdade do comportamento esperado.
- Qualquer divergência encontrada entre a aplicação e a documentação será tratada como **possível bug** e registrada com a ressalva de que a documentação também pode estar desatualizada.