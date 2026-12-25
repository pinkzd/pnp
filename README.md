# Pink & Punk • Widgets nativos para iPhone

Projeto-fonte para iOS 17 ou posterior. Precisa de Mac, Xcode compatível com o iPhone, XcodeGen e uma equipe de assinatura com acesso ao Keychain compartilhado. Este ZIP não é um aplicativo instalável.

## Instalação

1. Extraia a pasta no Mac. Instale o XcodeGen pelo Homebrew com `brew install xcodegen` se necessário.
2. Na pasta do project.yml, execute `xcodegen generate` e `open PinkPunk.xcodeproj`. Se precisar de identificadores exclusivos, altere BASE_ID no project.yml e gere novamente.
3. Em Signing & Capabilities escolha a mesma equipe em PinkPunk e PinkWidgets. Confira o mesmo grupo de Keychain nos dois destinos. Não compartilhe certificados, senhas ou códigos.
4. Escolha o iPhone como destino, selecione o esquema PinkPunk e use Run. Se solicitado, siga as instruções de desenvolvimento do Xcode no aparelho.
5. Abra Pink & Punk e entre uma vez com a conta do jogo. O app usa o Supabase já configurado. Só a sessão é armazenada no Keychain local. O login antigo do Scriptable não é importado.
6. Segure a Tela de Início, escolha Editar e Adicionar Widget. Procure Pink & Punk e adicione os três modelos médios. Mantenha os widgets antigos até validar estes.

## Teste no aparelho desbloqueado

Os botões fazem alterações reais. Um toque no fundo pode abrir o app nativo. Os botões não usam links. Aguarde a atualização da tela antes de tocar novamente.

- Meu Amor envia Carinho ou Beijo ao outro perfil. Confira a chegada no jogo, respeitando a pausa de carinhos.
- Ritinha permite Alimentar e Brincar. Brincar consome energia. Confira os níveis no jogo. O limite de pétalas continua valendo.
- Recados & Lembretes mostra a próxima tarefa permitida. Crie uma tarefa descartável sem repetição no jogo, confira se é a exibida e teste +10 min. Após atualizar, confira novamente a tarefa antes de usar Concluir. Enviar ♥ envia imediatamente o bilhete “Pensei em você ♥” para o outro perfil. Não há edição de texto no widget.
- Sem conexão, confira o estado no jogo antes de repetir uma ação sem confirmação. O sistema controla o intervalo de atualização.
- Desconectar remove a sessão deste app no aparelho. Remova os widgets ao compartilhar o celular. Os dados do jogo permanecem no servidor.

## Validação pendente

Compilar e assinar no Xcode, verificar login, sessão compartilhada, renovação, ações e atualização em iPhone físico. Nenhuma mudança de esquema é necessária.

## Compilação na nuvem

A branch codex/ios-widgets usa o GitHub Actions para gerar um IPA sem assinatura de distribuição. A assinatura ad hoc conserva o grupo da extensão para a assinatura no aparelho. Na instalação pelo AltStore Classic, mantenha as extensões. Quando o AltStore informa o grupo compartilhado, o app guarda a sessão no grupo protegido pelo bloqueio do iOS e excluído do backup. A assinatura precisa permitir esse grupo. Valide no aparelho antes de substituir os widgets atuais.
