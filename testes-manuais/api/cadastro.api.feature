# language: pt
@api @funcional
Funcionalidade: Cadastro de pessoa (API)
            Como cliente da API da Loja PPP
            Quero cadastrar uma conta em POST /api/auth/register
            Para poder autenticar e usar o carrinho
            # Pré-condição geral: reiniciar a aplicação antes de executar
            # ATENÇÃO: confirmar no Swagger o status e as mensagens exatas de cada resposta

  Cenário: Cadastro realizado com sucesso
    Quando envio um POST para "/api/auth/register" com nome "Lays Teste", e-mail "lays.teste@email.com" e senha "123456"
    Então a solicitação deve retornar o status HTTP 201

  Cenário: Cadastro não realizado quando o e-mail já está cadastrado
    Quando envio um POST para "/api/auth/register" com nome "Ana Silva", e-mail "ana@email.com" e senha "123456"
    Então a solicitação deve retornar o status HTTP 409
    E o campo de erro deve ser igual a `Já existe um usuário cadastrado com este e-mail.`

  Esquema do Cenário: Cadastro não realizado com dados inválidos
    Quando envio um POST para "/api/auth/register" com nome "<nome>", e-mail "<email>" e senha "<senha>"
    Então a solicitação deve retornar o status HTTP 400
    E o campo de erro deve ser igual a `<mensagem>`

    Exemplos:
      | nome       | email           | senha  | mensagem                                     |
      | M          | novo1@email.com | 123456 | Informe um nome com pelo menos 2 caracteres. |
      | Lays Teste | ana@invalido    | 123456 | Informe um e-mail válido.                    |
      | Lays Teste | novo2@email.com |  12345 | A senha deve ter pelo menos 6 caracteres.    |
