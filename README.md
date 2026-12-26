# PEmoji — seletor de emojis do Perspicio OS (v0.1.0)

Pesquise em português ou inglês, navegue por 823 emojis em nove categorias
e copie o emoji escolhido. Os favoritos ficam no computador e o histórico
de recentes é opcional.

A interface usa C++17, Qt 6.7 ou superior e [Perspicio UI](https://github.com/PerspicioOS/perspicio-ui).

## Compilar no Debian 13 (amd64)

Com o repositório APT do Perspicio OS configurado e o pacote
`qml6-module-perspicio-ui` disponível (>= 0.1.4 e < 0.2~), execute na raiz do projeto

```bash
sudo apt update
sudo apt install build-essential dpkg-dev
sudo apt build-dep .
./build-deb.sh
sudo apt install ../pemoji_0.1.0_amd64.deb
pemoji
```

## Testes

Execute `python3 tests/catalog_test.py` para validar os dados.
Depois de instalar, execute `pemoji --self-test` e `pemoji --version`.

## Verificar o pacote da release

Na pasta com o pacote e o arquivo SHA256SUMS, use o GitHub CLI autenticado.

```bash
sha256sum -c SHA256SUMS
gh attestation verify pemoji_0.1.0_amd64.deb --repo PerspicioOS/pemoji --source-ref refs/tags/v0.1.0
```

## Licença

[MIT](LICENSE) © 2026 Perspicio OS.
