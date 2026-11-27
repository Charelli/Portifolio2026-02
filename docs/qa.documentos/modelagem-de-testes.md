# Modelagem de Testes — Loja PPP

**Técnicas aplicadas (Módulo 2):** Partição de Equivalência → Análise de Valor Limite (AVL) → Tabela de Decisão (permutação)
**Fonte das regras:** README do projeto e mensagens de validação observadas na aplicação

**Fluxo seguido:** ler a regra de negócio → aplicar partição de equivalência e valor limite → montar a permutação → levantar a quantidade de testes.

---

## 1. Regras de negócio analisadas

| ID | Regra | Funcionalidade |
|---|---|---|
| RN-01 | Pagamento em dinheiro (`cash`) dá 10% de desconto sobre o subtotal. O desconto não incide sobre o frete. Cartão (`credit_card`) não tem desconto. | Finalização de compra |
| RN-02 | A quantidade **total** de um produto no carrinho não pode passar do estoque (HTTP 422). O estoque é validado de novo e baixado ao finalizar a compra. | Carrinho |
| RN-03 | Cliente não VIP paga frete fixo de R$ 20,00. Cliente VIP tem frete grátis. | Finalização de compra |
| RN-04 | O cliente vira VIP quando o total gasto chega a R$ 300,00. A compra que atinge esse valor ainda paga frete. | Finalização de compra |
| RN-05 | Nome com pelo menos 2 caracteres. | Cadastro |
| RN-06 | Senha com pelo menos 6 caracteres e confirmação igual à senha. | Cadastro |
| RN-07 | E-mail em formato válido e ainda não cadastrado (duplicado retorna 409). | Cadastro |
| RN-08 | Quantidade no carrinho: número inteiro maior ou igual a 1 (HTTP 400 se inválida). | Carrinho |
| RN-09 | Forma de pagamento aceita: `cash` ou `credit_card` (HTTP 400 se inválida). | Finalização de compra |

---

## 2. Partição de Equivalência

Aplicada **somente a campos de entrada com regra de validação** (não a elementos de tela).

| Entrada | Regra | Partição válida | Partições inválidas | Representantes |
|---|---|---|---|---|
| Nome | RN-05 | 2 ou mais caracteres | Vazio; 1 caractere | "Lays Teste" / "" / "M" |
| Senha | RN-06 | 6 ou mais caracteres | Vazia; 1 a 5 caracteres | "123456" / "" / "12345" |
| Confirmação de senha | RN-06 | Igual à senha | Diferente da senha | "senha123" = "senha123" / "senha123" ≠ "senha456" |
| E-mail | RN-07 | Formato válido e não cadastrado | Formato inválido; já cadastrado | "lays.teste@email.com" / "ana@invalido" / "ana@email.com" |
| Quantidade (estoque 5) | RN-02, RN-08 | Inteiro de 1 até o estoque disponível | Menor que 1; acima do estoque; não inteiro | 3 / 0 / 6 / 1.5 |
| Produto | RN-02 | Com estoque | Sem estoque (Monitor) | Mouse / Monitor |
| Forma de pagamento | RN-09 | `cash`, `credit_card` | Outro valor; ausente | "cash" / "boleto" / vazio |
| Total gasto acumulado | RN-04 | Abaixo de R$ 300,00 (não VIP); R$ 300,00 ou mais (VIP) | — | R$ 270,00 / R$ 389,90 |

> **E-mail:** o README não define a regra de formato. Antes de classificar um valor como inválido (por exemplo, `mariana@invalido.co`), é preciso confirmar a regra. Até lá, ele fica como dúvida, e não como defeito.

---

## 3. Análise de Valor Limite (AVL)

Valores nas fronteiras das partições. Cada caso indica o resultado esperado.

### 3.1 Campos do cadastro

| ID | Regra | Valor testado | Posição | Resultado esperado |
|---|---|---|---|---|
| AVL-01 | Nome ≥ 2 | "" (0 caracteres) | Inválido | Erro de nome (confirmar a mensagem de campo vazio) |
| AVL-02 | Nome ≥ 2 | "M" (1) | Limite inválido | "Informe um nome com pelo menos 2 caracteres." |
| AVL-03 | Nome ≥ 2 | "Li" (2) | Limite válido | Cadastro aceito |
| AVL-04 | Nome ≥ 2 | "Lis" (3) | Acima do limite | Cadastro aceito |
| AVL-05 | Senha ≥ 6 | "" (0) | Inválido | Erro de senha (confirmar a mensagem de campo vazio) |
| AVL-06 | Senha ≥ 6 | "12345" (5) | Limite inválido | "A senha deve ter pelo menos 6 caracteres." |
| AVL-07 | Senha ≥ 6 | "123456" (6) | Limite válido | Cadastro aceito |
| AVL-08 | Senha ≥ 6 | "1234567" (7) | Acima do limite | Cadastro aceito |

### 3.2 Quantidade no carrinho vs. estoque (RN-02 e RN-08)

| ID | Produto (estoque) | Valor testado | Posição | Resultado esperado |
|---|---|---|---|---|
| AVL-09 | Mouse (5) | 0 | Limite inválido inferior | HTTP 400, "A quantidade deve ser um número inteiro maior ou igual a 1." |
| AVL-10 | Mouse (5) | 1 | Limite válido inferior | Adicionado |
| AVL-11 | Mouse (5) | 5 | Limite válido superior | Adicionado |
| AVL-12 | Mouse (5) | 6 | Limite inválido superior | HTTP 422, "Estoque insuficiente... Disponível: 5." |
| AVL-13 | Mouse (5) | 3 + 2 (adições sucessivas) | Limite válido (total 5) | Adicionado, carrinho com 5 |
| AVL-14 | Mouse (5) | 3 + 3 (adições sucessivas) | Limite inválido (total 6) | HTTP 422, carrinho continua com 3 |
| AVL-15 | Teclado (10) | 10 | Limite válido superior | Adicionado |
| AVL-16 | Teclado (10) | 11 | Limite inválido superior | HTTP 422 |
| AVL-17 | Mouse (5) | -1 | Inválido | HTTP 400 |
| AVL-18 | Mouse (5) | 1.5 | Inválido (não inteiro) | HTTP 400 (confirmar no Swagger) |
| AVL-19 | Monitor (0) | 1 | Produto sem estoque | HTTP 422, "O produto ... está sem estoque." |

### 3.3 Total gasto para virar VIP (RN-04)

| ID | Total gasto após a compra | Posição | Resultado esperado |
|---|---|---|---|
| AVL-20 | R$ 299,99 | Limite inválido | Não vira VIP |
| AVL-21 | R$ 300,00 | Limite válido | Vira VIP |
| AVL-22 | R$ 300,01 | Acima do limite | Vira VIP |

> **Observação:** com os dados iniciais, não dá para chegar exatamente a R$ 300,00 pelas compras (os valores dos produtos, descontos e frete não permitem). Esses três casos se verificam **lendo o código** (a comparação é `>=` ou `>`?) ou ajustando os dados iniciais em um ambiente de teste. Os casos TD-05, TD-06 e TD-08 cobrem o comportamento observável.

---

## 4. Tabela de Decisão

**Funcionalidade:** Finalização de Compra (`/carrinho` → `/pedido` e `POST /api/checkout`)

Duas condições combinadas mudam o resultado (RN-01, RN-03 e RN-04), então se aplica a permutação.

**Fórmula:**

```
subtotal = Σ (preço × quantidade)
desconto = 10% do subtotal, se dinheiro; senão 0
frete    = 0 se o cliente já for VIP; senão R$ 20,00
total    = subtotal − desconto + frete
```

### 4.1 Condições e saídas

| Tipo | Item | Valores possíveis |
|---|---|---|
| Entrada | C1 — Forma de pagamento | Dinheiro / Cartão de crédito |
| Entrada | C2 — Cliente já é VIP | Sim / Não |
| Saída | S1 — Desconto | 10% do subtotal / R$ 0,00 |
| Saída | S2 — Frete | R$ 0,00 / R$ 20,00 |

Combinações possíveis: 2 × 2 = **4 regras**.

### 4.2 Tabela de decisão

| | R1 | R2 | R3 | R4 |
|---|---|---|---|---|
| **C1 — Pagamento em dinheiro** | Sim | Sim | Não | Não |
| **C2 — Cliente VIP** | Não | Sim | Não | Sim |
| **S1 — Desconto de 10%** | Sim | Sim | Não | Não |
| **S2 — Frete de R$ 20,00** | Sim | Não | Sim | Não |

### 4.3 Casos de teste derivados

**Pré-condição geral:** reiniciar a aplicação antes de cada caso (banco em memória; o estoque é consumido a cada compra). Carrinho: 1 Teclado Mecânico (R$ 250,00), salvo indicação contrária.

| ID | Regra | Usuário | Pagamento | VIP? | Subtotal | Desconto | Frete | Total esperado | Total obtido | Status |
|---|---|---|---|---|---|---|---|---|---|---|
| TD-01 | R1 | ana@email.com | Dinheiro | Não | 250,00 | 25,00 | 20,00 | **245,00** | | |
| TD-02 | R2 | carla@email.com | Dinheiro | Sim | 250,00 | 25,00 | 0,00 | **225,00** | | |
| TD-03 | R3 | ana@email.com | Cartão | Não | 250,00 | 0,00 | 20,00 | **270,00** | | |
| TD-04 | R4 | carla@email.com | Cartão | Sim | 250,00 | 0,00 | 0,00 | **250,00** | | |

> TD-04 não está nos exemplos do README; o valor esperado vem da fórmula.

### 4.4 Casos complementares

| ID | Cenário | Usuário | Pagamento | Esperado | Obtido | Status |
|---|---|---|---|---|---|---|
| TD-05 | Compra que atinge R$ 300,00 ainda paga frete (1 Mouse, R$ 89,90) | bruno@email.com (total gasto R$ 280,00) | Cartão | Subtotal 89,90 + frete 20,00 = **109,90**. Bruno vira VIP (total gasto R$ 389,90). | | |
| TD-06 | Frete grátis vale a partir da compra seguinte (logo após o TD-05, **sem reiniciar**; 1 Mouse) | bruno@email.com | Cartão | Frete **R$ 0,00**, total **89,90** | | |
| TD-07 | Arredondamento do desconto (1 Mouse, R$ 89,90) | ana@email.com | Dinheiro | Desconto 8,99 + frete 20,00, total **100,91** | | |
| TD-08 | Cliente não VIP com compra abaixo de R$ 300,00 continua não VIP (1 Teclado) | ana@email.com (total gasto R$ 0,00) | Cartão | Total pago R$ 270,00. Ana **não** vira VIP: sem selo e sem mensagem de parabéns | | |

---

## 5. Quantidade de testes levantada

| Técnica | Casos | IDs |
|---|---|---|
| AVL — cadastro (nome e senha) | 8 | AVL-01 a AVL-08 |
| AVL — quantidade vs. estoque | 11 | AVL-09 a AVL-19 |
| AVL — limite do VIP (revisão de código) | 3 | AVL-20 a AVL-22 |
| Tabela de decisão | 8 | TD-01 a TD-08 |
| **Total** | **30** | |

Partições sem valor numérico (e-mail inválido, e-mail duplicado, senhas diferentes, pagamento inválido) já estão cobertas pelos cenários dos arquivos `.feature`.

---

## 6. Rastreabilidade

| Técnica | Onde está executável |
|---|---|
| Cadastro (AVL-01 a AVL-08) | `qa/features/web/cadastro.feature` e `qa/features/api/cadastro.feature` |
| Quantidade vs. estoque (AVL-09 a AVL-19) | `qa/features/web/carrinho.feature` e `qa/features/api/carrinho.feature` |
| Tabela de decisão (TD-01 a TD-08) | `qa/features/web/finalizacao-compra.feature` e `qa/features/api/finalizacao-compra.feature` (tags `@td-01` a `@td-08`) |

## 7. Registro da execução

| Data | Executado por | Casos passaram | Casos falharam | Issues abertos |
|---|---|---|---|---|
| | | | | |