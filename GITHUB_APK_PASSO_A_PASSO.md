# TopoPav Braziani — gerar APK pelo GitHub

## 1. Enviar os arquivos

1. Extraia o ZIP recebido do ChatGPT no computador.
2. Abra o repositório `TopoPav-Braziani` no GitHub.
3. Clique em **Add file > Upload files**.
4. Arraste **todo o conteúdo de dentro da pasta extraída** para a área de upload.
5. Confira se aparecem, entre outros, `lib`, `test`, `.github`, `pubspec.yaml` e `README.md`.
6. Em **Commit changes**, use a mensagem `Versao inicial TopoPav`.
7. Clique em **Commit changes**.

> Não envie o arquivo ZIP fechado. O GitHub precisa receber os arquivos e pastas extraídos.

## 2. Acompanhar a compilação

1. No repositório, clique na aba **Actions**.
2. Abra o fluxo **Build Android APK**.
3. Se o GitHub pedir autorização para Actions, habilite para o repositório.
4. Aguarde o fluxo terminar com indicador verde.

## 3. Baixar o APK

1. Abra a execução concluída.
2. Na área **Artifacts**, clique em **TopoPav-Braziani-APK**.
3. O GitHub baixará um ZIP contendo:
   - `TopoPav-Braziani.apk`
   - `TopoPav-Braziani.apk.sha256`
4. Extraia o ZIP e transfira o APK para o celular Android.

## Observação sobre assinatura

A primeira compilação serve para instalação e testes internos. Antes de distribuição comercial ou publicação na Google Play, deve ser criada uma chave de assinatura de produção e configurados `applicationId`, nome definitivo do pacote, ícone e versionamento. A chave privada nunca deve ser enviada em chat ou adicionada diretamente ao repositório.
