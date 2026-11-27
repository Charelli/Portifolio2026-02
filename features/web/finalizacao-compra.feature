# language: pt
@web @funcional
Funcionalidade: Finalização de compra (web)
Como cliente da Loja PPP
Quero finalizar a compra dos produtos no meu carrinho
Para registrar meu pedido e receber a confirmação da compra

# Pré-condição geral: reiniciar a aplicação antes de CADA cenário
# (cada compra consome estoque e altera o total gasto do cliente)

@td-03
Cenário: Finalizar compra com cartão de crédito
Dado que estou autenticado como "Ana Silva"
E tenho 1 unidade de "Teclado Mecânico" no carrinho
Quando seleciono "Cartão de crédito"
E clico em "Finalizar compra"
Então devo ser redirecionado para a página "/pedido"
E devo ver a mensagem "Compra finalizada com sucesso!"
E devo ver o produto "Teclado Mecânico" com quantidade 1
E o subtotal do pedido deve ser "R$ 250,00"
E o desconto do pedido deve ser "R$ 0,00"
E o frete do pedido deve ser "R$ 20,00"
E o total pago deve ser "R$ 270,00"
E o carrinho deve ficar vazio

@td-01
Cenário: Finalizar compra com pagamento em dinheiro
Dado que estou autenticado como "Ana Silva"
E tenho 1 unidade de "Teclado Mecânico" no carrinho
Quando seleciono "Dinheiro"
E clico em "Finalizar compra"
Então devo ver a mensagem "Compra finalizada com sucesso!"
E o subtotal do pedido deve ser "R$ 250,00"
E o desconto do pedido deve ser "R$ 25,00"
E o frete do pedido deve ser "R$ 20,00"
E o total pago deve ser "R$ 245,00"

@td-04
Cenário: Cliente VIP finaliza a compra no cartão sem pagar frete
Dado que estou autenticado como "Carla Lima"
E tenho 1 unidade de "Teclado Mecânico" no carrinho
Quando seleciono "Cartão de crédito"
E clico em "Finalizar compra"
Então devo ver a mensagem "Compra finalizada com sucesso!"
E o frete do pedido deve ser grátis
E o total pago deve ser "R$ 250,00"

@td-02
Cenário: Cliente VIP paga em dinheiro com desconto e sem frete
Dado que estou autenticado como "Carla Lima"
E tenho 1 unidade de "Teclado Mecânico" no carrinho
Quando seleciono "Dinheiro"
E clico em "Finalizar compra"
Então o desconto do pedido deve ser "R$ 25,00"
E o frete do pedido deve ser grátis
E o total pago deve ser "R$ 225,00"

@td-05
Cenário: Cliente se torna VIP ao atingir o valor mínimo em compras
Dado que estou autenticado como "Bruno Souza" com total gasto de "R$ 280,00"
E tenho 1 unidade de "Mouse Sem Fio" no carrinho
Quando seleciono "Cartão de crédito"
E clico em "Finalizar compra"
Então devo ver a mensagem "Compra finalizada com sucesso!"
E o total pago deve ser "R$ 109,90"
E devo ver a mensagem "Parabéns! Você se tornou cliente VIP e terá frete grátis nas próximas compras."
E minha conta deve estar marcada como VIP

@td-06
Cenário: Cliente que acabou de virar VIP tem frete grátis na compra seguinte
# Executar logo após o cenário anterior, SEM reiniciar a aplicação
Dado que estou autenticado como "Bruno Souza" e acabei de me tornar VIP
E tenho 1 unidade de "Mouse Sem Fio" no carrinho
Quando seleciono "Cartão de crédito"
E clico em "Finalizar compra"
Então o frete do pedido deve ser grátis
E o total pago deve ser "R$ 89,90"

@td-08
Cenário: Cliente não VIP permanece não VIP com total gasto abaixo de R$ 300,00
Dado que estou autenticado como "Ana Silva" com total gasto de "R$ 0,00"
E tenho 1 unidade de "Teclado Mecânico" no carrinho
Quando seleciono "Cartão de crédito"
E clico em "Finalizar compra"
Então o total pago deve ser "R$ 270,00"
E não devo ver a mensagem de cliente VIP
E minha conta não deve estar marcada como VIP

Cenário: Estoque é baixado após finalizar a compra
Dado que estou autenticado como "Ana Silva"
E o estoque de "Teclado Mecânico" é 10
E finalizei a compra de 1 unidade de "Teclado Mecânico"
Quando acesso a vitrine de produtos
Então devo ver "9 em estoque" para "Teclado Mecânico"

Cenário: Não finalizar compra quando o estoque ficou insuficiente
Dado que estou autenticado como "Ana Silva"
E tenho 5 unidades de "Mouse Sem Fio" no carrinho
E outro cliente finalizou a compra de 1 unidade de "Mouse Sem Fio"
Quando clico em "Finalizar compra" com "Cartão de crédito"
Então a mensagem `Estoque insuficiente para "Mouse Sem Fio". Disponível: 4.` deve ser exibida
E o pedido não deve ser criado
E o item deve continuar no carrinho
