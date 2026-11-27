# language: pt
@web @funcional
Funcionalidade: Gerenciamento do carrinho (web)
Como cliente da Loja PPP
Quero adicionar, alterar e remover produtos do carrinho
Para revisar os itens e os valores antes de finalizar a compra

# Pré-condição geral: reiniciar a aplicação antes de executar (estoque: Teclado 10, Mouse 5, Monitor 0)

Contexto:
Dado que estou autenticado como "Ana Silva"
E o carrinho da minha conta está vazio

Cenário: Adicionar um produto disponível ao carrinho
Quando acesso a vitrine de produtos
E adiciono 1 unidade de "Teclado Mecânico" ao carrinho
Então a mensagem "Produto adicionado ao carrinho. Itens no carrinho: 1." deve ser exibida
Quando acesso a página "/carrinho"
Então devo ver "Teclado Mecânico" no carrinho
E a quantidade do produto deve ser 1
E o subtotal deve ser "R$ 250,00"

Cenário: Adicionar quantidade igual ao estoque disponível
Quando acesso a vitrine de produtos
E adiciono 5 unidades de "Mouse Sem Fio" ao carrinho
Então a mensagem "Produto adicionado ao carrinho. Itens no carrinho: 5." deve ser exibida

Cenário: Não permitir que adições sucessivas ultrapassem o estoque
Dado que adicionei 3 unidades de "Mouse Sem Fio" ao carrinho
Quando adiciono mais 3 unidades de "Mouse Sem Fio" na vitrine
Então a mensagem `Estoque insuficiente para "Mouse Sem Fio". Disponível: 5.` deve ser exibida
E o carrinho deve continuar com 3 unidades de "Mouse Sem Fio"

Cenário: Produto sem estoque não pode ser adicionado
Quando acesso a vitrine de produtos
Então o produto "Monitor 24\" Full HD" deve exibir "Sem estoque"
E o botão "Adicionar ao carrinho" desse produto deve estar desabilitado

Cenário: Exibir o resumo do carrinho com pagamento no cartão
Dado que adicionei 1 unidade de "Teclado Mecânico" ao carrinho
Quando acesso a página "/carrinho"
Então o subtotal deve ser "R$ 250,00"
E o desconto deve ser "R$ 0,00"
E o frete deve ser "R$ 20,00"
E o total deve ser "R$ 270,00"

Cenário: Aplicar desconto ao selecionar pagamento em dinheiro
Dado que adicionei 1 unidade de "Teclado Mecânico" ao carrinho
Quando acesso a página "/carrinho"
E seleciono a forma de pagamento "Dinheiro"
Então o subtotal deve ser "R$ 250,00"
E o desconto deve ser "R$ 25,00"
E o frete deve ser "R$ 20,00"
E o total deve ser "R$ 245,00"

Cenário: Atualizar a quantidade de um produto no carrinho
Dado que adicionei 1 unidade de "Teclado Mecânico" ao carrinho
Quando altero a quantidade de "Teclado Mecânico" para 2
Então a quantidade do produto deve ser 2
E o total do item deve ser "R$ 500,00"
E o total do carrinho deve ser "R$ 520,00"

Cenário: Remover o último produto do carrinho
Dado que adicionei 1 unidade de "Teclado Mecânico" ao carrinho
Quando removo "Teclado Mecânico" do carrinho
Então devo ver a mensagem "Seu carrinho está vazio."
E a área de itens do carrinho não deve ser exibida
