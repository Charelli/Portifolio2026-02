# language: pt
@web @funcional

Funcionalidade: Login de cliente (Web)
  Como cliente da Loja PPP
  Quero entrar na minha conta
  Para montar meu carrinho e finalizar compras

  Contexto:
    Dado que estou na página de login

  Cenário: Login com credenciais válidas
    Quando informo o e-mail "ana@email.com" e a senha "123456"
    E envio o formulário de login
    Então devo ser autenticada com sucesso
    E devo conseguir acessar o carrinho

  Cenário: Login com senha incorreta
    Quando informo o e-mail "ana@email.com" e a senha "senha-errada"
    E envio o formulário de login
    Então devo ver uma mensagem informando que e-mail ou senha estão incorretos
    E não devo ser autenticada

  Cenário: Login com e-mail não cadastrado
    Quando informo o e-mail "naoexiste@email.com" e a senha "123456"
    E envio o formulário de login
    Então devo ver uma mensagem informando que e-mail ou senha estão incorretos
    E não devo ser autenticada

  Cenário: Login com campos vazios
    Quando deixo o e-mail e a senha em branco
    E envio o formulário de login
    Então devo ver a indicação de que os campos são obrigatórios
    E não devo ser autenticada

  Cenário: Login sem preencher a senha
    Quando informo o e-mail "ana@email.com" e deixo a senha em branco
    E envio o formulário de login
    Então devo ver a indicação de que a senha é obrigatória
    E não devo ser autenticada

  Cenário: Acesso ao carrinho sem estar logada
    Dado que não estou autenticada
    Quando tento acessar a página "/carrinho"
    Então não devo conseguir visualizar o carrinho
    E devo ser direcionada para a página de login

  Esquema do Cenário: Login com cada usuário de teste
    Quando informo o e-mail "<email>" e a senha "123456"
    E envio o formulário de login
    Então devo ser autenticada com sucesso

    Exemplos:
      | email           |
      | ana@email.com   |
      | bruno@email.com |
      | carla@email.com |
