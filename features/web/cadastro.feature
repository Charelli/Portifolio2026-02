# language: pt
@web @funcional
Funcionalidade: Cadastro de pessoa (web)
Como visitante da Loja PPP
Quero criar uma conta
Para poder acessar as funcionalidades da loja

# Pré-condição geral: reiniciar a aplicação antes de executar (dados iniciais originais)

Contexto:
Dado que acesso a página "/cadastro"

Cenário: Cadastro realizado com sucesso
Quando informo o nome "Lays Teste"
E informo o e-mail único "lays.teste@email.com"
E informo a senha "123456"
E confirmo a senha "123456"
E clico em "Cadastrar"
Então devo ser redirecionado para a página de login
E a mensagem "Cadastro realizado! Faça login para continuar." deve ser exibida

Cenário: Cadastro não realizado com nome menor que 2 caracteres
Quando informo o nome "M"
E informo um e-mail válido e ainda não cadastrado
E informo uma senha com pelo menos 6 caracteres
E confirmo a mesma senha
E clico em "Cadastrar"
Então a mensagem "Informe um nome com pelo menos 2 caracteres." deve ser exibida

Cenário: Cadastro não realizado com e-mail inválido
Quando informo um nome com pelo menos 2 caracteres
E informo o e-mail "ana@invalido"
E informo uma senha com pelo menos 6 caracteres
E confirmo a mesma senha
E clico em "Cadastrar"
Então a mensagem "Informe um e-mail válido." deve ser exibida

Cenário: Cadastro não realizado com senha menor que 6 caracteres
Quando informo um nome com pelo menos 2 caracteres
E informo um e-mail válido e ainda não cadastrado
E informo a senha "12345"
E confirmo a mesma senha
E clico em "Cadastrar"
Então a mensagem "A senha deve ter pelo menos 6 caracteres." deve ser exibida

Cenário: Cadastro não realizado quando as senhas são diferentes
Quando informo um nome com pelo menos 2 caracteres
E informo um e-mail válido e ainda não cadastrado
E informo a senha "senha123"
E confirmo a senha "senha456"
E clico em "Cadastrar"
Então a mensagem "As senhas não conferem." deve ser exibida

Cenário: Cadastro não realizado quando o e-mail já está cadastrado
Dado que já existe uma conta cadastrada com o e-mail "ana@email.com"
Quando informo um nome com pelo menos 2 caracteres
E informo o e-mail "ana@email.com"
E informo uma senha com pelo menos 6 caracteres
E confirmo a mesma senha
E clico em "Cadastrar"
Então a mensagem "Já existe um usuário cadastrado com este e-mail." deve ser exibida
