# Informa-esJHSFCADASTRO v4 • iwykywtjwcldasngbkfu

1. Supabase
Abra https://supabase.com/dashboard/project/iwykywtjwcldasngbkfu/sql/new
Cole o conteúdo completo de supabase.sql e execute. Guarde o resultado codigo_de_ativacao em local privado. O script mantém os registros existentes da estrutura anterior neste projeto. Cada execução troca o código de ativação para todos os navegadores. Dados do outro projeto não são transferidos.

2. GitHub
Extraia o ZIP. Envie somente index.html para a raiz da branch main, substituindo o arquivo de mesmo nome. Não envie o ZIP, código de ativação ou chaves secretas. Confirme em Commit changes.
https://github.com/LuizRyan/Informa-esJHSF/upload/main

Em Settings > Pages, use Deploy from a branch, main, / (root) e Save. Caso tenha outro workflow publicando no mesmo endereço, desative apenas a publicação antiga para evitar sobrescritas. Confira em Actions se a publicação do novo commit terminou com sucesso.

3. Teste sem gravar
Abra https://luizryan.github.io/Informa-esJHSF/index.html?v=4#teste
O título da aba começa por Cadastro v4. O teste chama a função com dados nulos, sem inserir linhas. Se aparecer o aviso antigo “Configure a URL”, outra versão está sendo exibida. Confira a origem de publicação e o commit em Actions.
O teste verifica o acesso à função, sem validar o código de ativação ou a escrita.

4. Uso
Abra https://luizryan.github.io/Informa-esJHSF/
Preencha um cadastro fictício e clique em Salvar. Cole o código gerado pelo SQL na primeira vez. Não use uma chave de API nesse campo. Confira no Table Editor, esquema cadastro_privado, tabela registros.
O código fica no armazenamento local do navegador. Outros sites da mesma origem podem acessá-lo. Use um perfil e uma origem de confiança. Para revogar o código, execute o SQL novamente. O formulário envia os campos ao Supabase e não oferece consulta aos registros. Use dados reais apenas com autorização da empresa.
