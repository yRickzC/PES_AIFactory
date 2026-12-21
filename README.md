# PES_AIFactory

Starter project Godot 4.4.1 com pipeline de build e deploy.

## Builds automáticos

Cada push na `master` e cada pull request direcionado a ela gera:

- **Android:** APK de debug para dispositivos ARM64.
- **Web:** portal publicado no GitHub Pages quando o push é feito na `master`: `/jogo/` abre o export HTML5 do Godot e `/wiki/` abre a wiki compilada de [`brain/Docs/`](brain/Docs/).
- **Desktop:** executável Windows x86_64 (.exe).

O portal separa a build jogável do Brain. A wiki reúne a visão de jogo, sistemas, progressão e a auditoria da versão 1.0; ela e o jogo Web são publicados juntos no Pages.

Os arquivos também ficam disponíveis em **Actions → execução do workflow → Artifacts**. O workflow pode ser iniciado manualmente em **Actions → Godot builds → Run workflow**.

## Ativar o GitHub Pages

Na primeira execução, abra **Settings → Pages** e escolha **GitHub Actions** como fonte de publicação. Depois, os pushes na `master` publicam o build Web automaticamente. A URL do site aparece no job **Deploy Web to GitHub Pages**.

## Graphify

O skill Codex do Graphify está versionado em `.codex/skills/graphify/`, com as instruções de uso em `AGENTS.md`. Instale a CLI no ambiente com `uv tool install graphifyy`; depois, no Codex, invoque `$graphify .` na raiz do projeto. O grafo e os relatórios ficam em `graphify-out/`.

## Exportar localmente

Instale Godot 4.4.1 e os templates de exportação correspondentes. Para Android, instale também o JDK 17 e o Android SDK.

```sh
godot --headless --editor --path . --quit
mkdir -p build/android build/web/jogo build/windows
godot --headless --path . --export-debug "Android" build/android/AIFactory.apk
godot --headless --path . --export-release "Web" build/web/jogo/index.html
godot --headless --path . --export-release "Windows Desktop" build/windows/AIFactory.exe
mkdir -p build/web/wiki
cp -R site/. build/web/
cp -R brain/Docs/. build/web/wiki/
```

O APK do pipeline é assinado com a chave de debug e serve para desenvolvimento. Para publicar na Play Store, configure uma chave de release como secret do GitHub e ajuste o export Android para gerar um pacote de release/AAB.
