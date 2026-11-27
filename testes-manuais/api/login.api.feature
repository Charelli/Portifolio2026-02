# language: pt
@api @funcional

Funcionalidade: Login de cliente (API)
  Como consumidor da API da Loja PPP
  Quero autenticar um cliente
  Para obter um token JWT e acessar rotas protegidas

  Cenário: Login com credenciais válidas retorna token
    Quando envio POST para "/api/auth/login" com o corpo:
      """
      { "email": "ana@email.com", "password": "123456" }
      """
    Então o status da resposta deve ser 200
    E a resposta deve conter um token JWT

  Cenário: Login com senha incorreta
    Quando envio POST para "/api/auth/login" com o corpo:
      """
      { "email": "ana@email.com", "password": "senha-errada" }
      """
    Então o status da resposta deve ser 401
    E a resposta não deve conter token

  Cenário: Login com e-mail não cadastrado
    Quando envio POST para "/api/auth/login" com o corpo:
      """
      { "email": "naoexiste@email.com", "password": "123456" }
      """
    Então o status da resposta deve ser 401
    E a resposta não deve conter token

  Cenário: Login sem o campo e-mail
    Quando envio POST para "/api/auth/login" com o corpo:
      """
      { "password": "123456" }
      """
    Então o status da resposta deve ser 400

  Cenário: Login sem o campo senha
    Quando envio POST para "/api/auth/login" com o corpo:
      """
      { "email": "ana@email.com" }
      """
    Então o status da resposta deve ser 400

  Cenário: Login com JSON malformado
    Quando envio POST para "/api/auth/login" com um corpo JSON malformado
    Então o status da resposta deve ser 400

  Cenário: Rota protegida sem token
    Quando envio GET para "/api/cart" sem o cabeçalho Authorization
    Então o status da resposta deve ser 401

  Cenário: Rota protegida com token inválido
    Quando envio GET para "/api/cart" com o cabeçalho "Authorization: Bearer token-invalido"
    Então o status da resposta deve ser 401

  Cenário: Rota protegida com token válido
    Dado que fiz login com "ana@email.com" e "123456" e obtive um token
    Quando envio GET para "/api/users/me" com esse token no cabeçalho Authorization
    Então o status da resposta deve ser 200
    E a resposta deve conter os dados do cliente
