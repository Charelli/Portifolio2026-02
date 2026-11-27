# language: pt
@api @funcional
Funcionalidade: Finalização de compra (API)
            Como cliente da API da Loja PPP
            Quero finalizar a compra em POST /api/checkout
            Para registrar o pedido com desconto, frete e total corretos
            # Pré-condição geral: reiniciar a aplicação antes de CADA cenário
            # ATENÇÃO: confirmar no Swagger o status de sucesso (200 ou 201) e os nomes dos campos da resposta

  @tabela-de-decisao
  Esquema do Cenário: Calcular desconto, frete e total conforme pagamento e perfil do cliente
    Dado que tenho o token de autenticação de "<usuário>"
    E tenho 1 unidade de "Teclado Mecânico" no carrinho
    Quando envio um POST para "/api/checkout" com paymentMethod "<pagamento>"
    Então a solicitação deve retornar um status HTTP de sucesso
    E o subtotal do pedido deve ser 250.00
    E o desconto do pedido deve ser <desconto>
    E o frete do pedido deve ser <frete>
    E o total pago deve ser <total>

    Exemplos:
      | caso  | usuário    | pagamento   | desconto | frete | total  |
      | TD-01 | Ana Silva  | cash        |    25.00 | 20.00 | 245.00 |
      | TD-02 | Carla Lima | cash        |    25.00 |  0.00 | 225.00 |
      | TD-03 | Ana Silva  | credit_card |     0.00 | 20.00 | 270.00 |
      | TD-04 | Carla Lima | credit_card |     0.00 |  0.00 | 250.00 |

  @td-05
  Cenário: Cliente se torna VIP ao atingir o valor mínimo em compras
    Dado que tenho o token de autenticação de "Bruno Souza"
    E tenho 1 unidade de "Mouse Sem Fio" no carrinho
    Quando envio um POST para "/api/checkout" com paymentMethod "credit_card"
    Então o frete do pedido deve ser 20.00
    E o total pago deve ser 109.90
    Quando envio um GET para "/api/users/me"
    Então o total gasto deve ser 389.90
    E o cliente deve estar marcado como VIP

  @td-06
  Cenário: Cliente que acabou de virar VIP tem frete grátis na compra seguinte
            # Executar logo após o cenário anterior, SEM reiniciar a aplicação
    Dado que tenho o token de autenticação de "Bruno Souza"
    E tenho 1 unidade de "Mouse Sem Fio" no carrinho
    Quando envio um POST para "/api/checkout" com paymentMethod "credit_card"
    Então o frete do pedido deve ser 0.00
    E o total pago deve ser 89.90

  @td-07
  Cenário: Arredondar corretamente o desconto em dinheiro
    Dado que tenho o token de autenticação de "Ana Silva"
    E tenho 1 unidade de "Mouse Sem Fio" no carrinho
    Quando envio um POST para "/api/checkout" com paymentMethod "cash"
    Então o desconto do pedido deve ser 8.99
    E o total pago deve ser 100.91

  @td-08
  Cenário: Cliente não VIP permanece não VIP com total gasto abaixo de R$ 300,00
    Dado que tenho o token de autenticação de "Ana Silva"
    E tenho 1 unidade de "Teclado Mecânico" no carrinho
    Quando envio um POST para "/api/checkout" com paymentMethod "credit_card"
    Então o total pago deve ser 270.00
    Quando envio um GET para "/api/users/me"
    Então o total gasto deve ser 270.00
    E o cliente não deve estar marcado como VIP

  Cenário: Estoque é baixado após finalizar a compra
    Dado que tenho o token de autenticação de "Ana Silva"
    E tenho 1 unidade de "Teclado Mecânico" no carrinho
    Quando envio um POST para "/api/checkout" com paymentMethod "cash"
    E envio um GET para "/api/products"
    Então o estoque de "Teclado Mecânico" deve ser 9
    E o carrinho deve ficar vazio

  Cenário: Prévia do pedido em dinheiro
    Dado que tenho o token de autenticação de "Ana Silva"
    E tenho 1 unidade de "Teclado Mecânico" no carrinho
    Quando envio um GET para "/api/checkout/summary?paymentMethod=cash"
    Então a solicitação deve retornar um status HTTP de sucesso
    E o desconto deve ser 25.00
    E o frete deve ser 20.00
    E o total deve ser 245.00

  Cenário: Não finalizar compra com o carrinho vazio
    Dado que tenho o token de autenticação de "Ana Silva"
    E o carrinho da minha conta está vazio
    Quando envio um POST para "/api/checkout" com paymentMethod "credit_card"
    Então a solicitação deve retornar o status HTTP 422
    E o campo de erro deve ser igual a `O carrinho está vazio.`
    E nenhum pedido deve ser criado

  Esquema do Cenário: Não finalizar compra com forma de pagamento inválida ou ausente
    Dado que tenho o token de autenticação de "Ana Silva"
    E tenho 1 unidade de "Teclado Mecânico" no carrinho
    Quando envio um POST para "/api/checkout" com paymentMethod "<pagamento>"
    Então a solicitação deve retornar o status HTTP 400
    E o pedido não deve ser criado
    E o item deve continuar no carrinho

    Exemplos:
      | pagamento |
      | boleto    |
      |           |

  Cenário: Não finalizar compra quando o estoque ficou insuficiente
    Dado que tenho o token de autenticação de "Ana Silva"
    E tenho 5 unidades de "Mouse Sem Fio" no carrinho
    E outro cliente finalizou a compra de 1 unidade de "Mouse Sem Fio"
    Quando envio um POST para "/api/checkout" com paymentMethod "credit_card"
    Então a solicitação deve retornar o status HTTP 422
    E o campo de erro deve ser igual a `Estoque insuficiente para "Mouse Sem Fio". Disponível: 4.`
    E o pedido não deve ser criado
    E o item deve continuar no carrinho

  Cenário: Não finalizar compra sem estar autenticado
    Dado que não envio token de autenticação
    Quando envio um POST para "/api/checkout" com paymentMethod "cash"
    Então a solicitação deve retornar o status HTTP 401
