# PES_AIFactory

Starter project Godot 4.4.1 com pipeline de build e deploy.

## Builds automáticos

Cada push na `master` e cada pull request direcionado a ela gera:

- **Android:** APK de debug para dispositivos ARM64.
- **Web:** export HTML5, publicado no GitHub Pages quando o push é feito na `master`.
- **Desktop:** executável Linux x86_64.

Os arquivos também ficam disponíveis em **Actions → execução do workflow → Artifacts**. O workflow pode ser iniciado manualmente em **Actions → Godot builds → Run workflow**.

## Ativar o GitHub Pages

Na primeira execução, abra **Settings → Pages** e escolha **GitHub Actions** como fonte de publicação. Depois, os pushes na `master` publicam o build Web automaticamente. A URL do site aparece no job **Deploy Web to GitHub Pages**.

## Exportar localmente

Instale Godot 4.4.1 e os templates de exportação correspondentes. Para Android, instale também o JDK 17 e o Android SDK.

```sh
godot --headless --editor --path . --quit
mkdir -p build/android build/web build/desktop
godot --headless --path . --export-debug "Android" build/android/PES_AIFactory.apk
godot --headless --path . --export-release "Web" build/web/index.html
godot --headless --path . --export-release "Linux" build/desktop/PES_AIFactory.x86_64
```

O APK do pipeline é assinado com a chave de debug e serve para desenvolvimento. Para publicar na Play Store, configure uma chave de release como secret do GitHub e ajuste o export Android para gerar um pacote de release/AAB.
