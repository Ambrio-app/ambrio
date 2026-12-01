# Como conferir o APK que você baixou

O APK das [Releases](https://github.com/Ambrio-app/ambrio/releases) é assinado com a chave do projeto.
Conferir as duas coisas abaixo diz que o arquivo é o que foi publicado e que veio de quem assina o
projeto (Ambrio, antes chamado IziFnc).

## 1. Impressão digital do arquivo (SHA-256)

```bash
sha256sum Ambrio-1.3.1-arm64.apk        # Linux e macOS: shasum -a 256
Get-FileHash Ambrio-1.3.1-arm64.apk     # Windows (PowerShell)
```

O resultado tem de ser igual ao da tabela (e ao das notas da Release).

## 2. Certificado de assinatura

Com o `apksigner` do Android SDK (pasta `build-tools`):

```bash
apksigner verify --print-certs Ambrio-1.3.1-arm64.apk
```

Deve dizer `Verifies` e mostrar o certificado `CN=IziFnc, O=IziFnc, C=BR` (o nome do certificado continua o antigo, de propósito: é a mesma chave de sempre) com o SHA-256 da tabela.
O certificado é o mesmo em todas as versões: se mudar, **não instale** e abra uma issue.

## Valores publicados

| Versão | SHA-256 do APK (`arm64`) |
|---|---|
| 1.3.1 | `76fbca3ce7ad47444ae4c931f9e74e6a15b2cf91524b97aa3c3f91b883cfe973` |
| 1.3.0 | `fd8ce6d912bd3951d6a1039c908a2c1db240fc6d5d5e33049f22ea84c29ac5a3` |
| 1.2.0 | `af7b26726da5c05cb8cb008f2e4f104c4dfc1b464fffa6319d8ebf1a8b4cfa74` |
| 1.1.1 | `c88f9146d8ae933adf29ec35f50ff068115be826f98b13d07971b0b4e1eb6557` |
| 1.1.0 | `b0a9083732c268fbc0b39847c66937f69744653787f713ea260e2373a7a36bc8` |
| 1.0.4 | `1cdc037249a4035d191ad34ee90bc297cf61755113f9af8b983a1d55b1d31909` |
| 1.0.2 | `3853b7aa31bcb1f42bf85b8895c44b31a9adb3de31d7f6b3c00f606b586db1f4` |
| 1.0.1 | `3866365c3191a3a8a4eb97eb13a5855bdd8e09e6d55c3ff639598d7ab484f78f` |

| | SHA-256 do certificado de assinatura |
|---|---|
| Todas as versões | `63eae372c75778c2abddaadf016dbe4bd0845a557a9e7bd202db316497ab4313` |

Cada versão nova acrescenta uma linha à primeira tabela.
