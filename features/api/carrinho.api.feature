# language: pt
@api @funcional
Funcionalidade: Gerenciamento do carrinho (API)
            Como cliente da API da Loja PPP
            Quero gerenciar o carrinho em /api/cart
            Para garantir que as regras de estoque e de quantidade sejam respeitadas
            # Pré-condição geral: reiniciar a aplicação antes de executar (estoque: Teclado 10, Mouse 5, Monitor 0)
            # ATENÇÃO: confirmar no Swagger o status de sucesso (200 ou 201) e as mensagens exatas

  Contexto:
    Dado que tenho o token de autenticação de "Ana Silva"
    E o carrinho da minha conta está vazio

  Cenário: Adicionar um produto disponível ao carrinho
    Quando envio um POST para "/api/cart/items" com 1 unidade de "Teclado Mecânico"
    Então a solicitação deve retornar um status HTTP de sucesso
    E o carrinho deve conter 1 unidade de "Teclado Mecânico"

  Cenário: Adicionar quantidade igual ao estoque disponível
    Quando envio um POST para "/api/cart/items" com 5 unidades de "Mouse Sem Fio"
    Então a solicitação deve retornar um status HTTP de sucesso
    E o carrinho deve conter 5 unidades de "Mouse Sem Fio"

  Cenário: Não permitir que adições sucessivas ultrapassem o estoque
    Dado que adicionei 3 unidades de "Mouse Sem Fio" ao carrinho
    Quando envio um POST para "/api/cart/items" com 3 unidades de "Mouse Sem Fio"
    Então a solicitação deve retornar o status HTTP 422
    E o campo de erro deve ser igual a `Estoque insuficiente para "Mouse Sem Fio". Disponível: 5.`
    E o carrinho deve continuar com 3 unidades de "Mouse Sem Fio"

  Cenário: Não adicionar quantidade superior ao estoque disponível
    Quando envio um POST para "/api/cart/items" com 6 unidades de "Mouse Sem Fio"
    Então a solicitação deve retornar o status HTTP 422
    E o campo de erro deve ser igual a `Estoque insuficiente para "Mouse Sem Fio". Disponível: 5.`
    E o carrinho deve continuar vazio

  Cenário: Não adicionar produto sem estoque
    Quando envio um POST para "/api/cart/items" com 1 unidade de "Monitor 24\" Full HD"
    Então a solicitação deve retornar o status HTTP 422
    E o campo de erro deve ser igual a `O produto "Monitor 24" Full HD" está sem estoque.`
    E o carrinho deve continuar vazio

  Esquema do Cenário: Não aceitar quantidade inválida
    Quando envio um POST para "/api/cart/items" com <quantidade> unidade(s) de "Mouse Sem Fio"
    Então a solicitação deve retornar o status HTTP 400
    E o campo de erro deve ser igual a `A quantidade deve ser um número inteiro maior ou igual a 1.`
    E o carrinho deve continuar vazio

    Exemplos:
      | quantidade |
      |          0 |
      |         -1 |
      |        1.5 |

  Cenário: Não atualizar a quantidade acima do estoque
    Dado que adicionei 1 unidade de "Mouse Sem Fio" ao carrinho
    Quando envio um PATCH para "/api/cart/items/{productId}" com a quantidade 6
    Então a solicitação deve retornar o status HTTP 422
    E o carrinho deve continuar com 1 unidade de "Mouse Sem Fio"

  Cenário: Atualizar a quantidade de um produto no carrinho
    Dado que adicionei 1 unidade de "Teclado Mecânico" ao carrinho
    Quando envio um PATCH para "/api/cart/items/{productId}" com a quantidade 2
    Então a solicitação deve retornar um status HTTP de sucesso
    E o carrinho deve conter 2 unidades de "Teclado Mecânico"

  Cenário: Remover um produto do carrinho
    Dado que adicionei 1 unidade de "Teclado Mecânico" ao carrinho
    Quando envio um DELETE para "/api/cart/items/{productId}"
    Então a solicitação deve retornar um status HTTP de sucesso
    E o carrinho deve ficar vazio

  Cenário: Não consultar o carrinho sem estar autenticado
    Dado que não envio token de autenticação
    Quando envio um GET para "/api/cart"
    Então a solicitação deve retornar o status HTTP 401
