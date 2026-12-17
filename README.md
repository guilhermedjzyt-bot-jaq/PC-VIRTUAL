# DKZYT VIRTUAL PC

Projeto Android + Termux + QEMU para executar um desktop Linux ARM64 dentro do Android.

## O que este projeto realmente entrega

- APK Android (painel auxiliar) compilado pelo GitHub Actions.
- Scripts Termux para instalar QEMU, baixar uma imagem Debian ARM64 cloud e iniciar/parar a VM.
- Provisionamento cloud-init para instalar XFCE, Firefox ESR, Git, Python, Node.js, Docker Engine, VS Code (quando o repositório ARM64 estiver disponível), curl, wget, nmap e utilitários.
- Desktop gráfico acessível por VNC, usando um aplicativo cliente VNC no Android.
- Personalização do papel de parede pelo XFCE.

**Importante:** o APK é um painel auxiliar. O QEMU é instalado no Termux, não embutido no APK. Isso evita distribuir binários nativos incompatíveis ou contornar as restrições do Android. O convidado é Debian ARM64, não Windows/x86.

## Requisitos

- Android ARM64; Android 10 ou superior recomendado.
- Termux instalado de uma fonte oficial e atualizado.
- Armazenamento livre: pelo menos 25 GB recomendado.
- Memória física suficiente para Android + QEMU + sistema convidado. Em celulares comuns, comece com 1–2 GB para a VM. **64 GB não são viáveis em celulares que não possuem essa memória física.**
- Um cliente VNC para Android. O VNC será encaminhado somente para `127.0.0.1` no host.

TCG é emulação por software e pode ser lenta. A quantidade de vCPUs e RAM é limitada pelo aparelho; aumentar valores além dos recursos físicos pode causar encerramentos pelo Android.

## Instalação

1. Instale o Termux e abra-o.
2. Atualize os pacotes:
   ```sh
   pkg update -y && pkg upgrade -y
   ```
3. Clone o repositório:
   ```sh
   pkg install git -y
   git clone https://github.com/SEU_USUARIO/DKZYT-VIRTUAL-PC.git
   cd DKZYT-VIRTUAL-PC
   ```
4. Instale e prepare a VM:
   ```sh
   chmod +x scripts/*.sh
   ./scripts/setup-vm.sh
   ```
5. Inicie:
   ```sh
   ./scripts/start-vm.sh
   ```
6. Na primeira inicialização, aguarde o cloud-init concluir a instalação. O primeiro boot precisa de internet e pode demorar.
7. O console gráfico do QEMU fica em `127.0.0.1:5900`. Para entrar no Debian após o primeiro boot, use:
   ```sh
   ssh -p 2222 -i "$HOME/dkzyt-vm/id_ed25519" dkzyt@127.0.0.1
   ```
   No convidado, configure uma senha VNC e inicie o XFCE:
   ```sh
   mkdir -p ~/.vnc
   printf '#!/bin/sh\\nstartxfce4\\n' > ~/.vnc/xstartup
   chmod +x ~/.vnc/xstartup
   vncpasswd
   vncserver :1 -localhost no -SecurityTypes VncAuth
   ```
   Conecte um cliente VNC Android a `127.0.0.1:5901`. O encaminhamento é limitado ao loopback do Android. A chave SSH privada fica em `$HOME/dkzyt-vm/id_ed25519`; não compartilhe esse arquivo.

## Configuração

Edite `vm.conf` antes de iniciar:

```sh
nano vm.conf
```

Variáveis disponíveis:
- `VM_RAM_MB`: RAM do convidado em MiB.
- `VM_CPUS`: vCPUs.
- `VM_DISK_GB`: tamanho máximo do disco virtual.
- `VM_VNC_PORT`: porta VNC encaminhada no Android.
- `VM_SSH_PORT`: porta SSH encaminhada no Android.

O disco qcow2 é thin-provisioned: seu tamanho máximo não é reservado integralmente de imediato.

## Papel de parede

Dentro do desktop XFCE:
1. Clique com o botão direito na área de trabalho.
2. Escolha **Desktop Settings / Configurações da área de trabalho**.
3. Selecione uma imagem ou adicione sua própria imagem.
4. Para copiar uma imagem do Android para o convidado, use SCP/SFTP ou baixe a imagem pelo navegador do convidado.

## Aplicativos

O provisionamento instala pacotes disponíveis para Debian ARM64. VS Code é tentado pelo repositório oficial quando suportado. Alguns aplicativos x86/Windows não possuem versão ARM64. Docker dentro de QEMU pode ter limitações de desempenho e de recursos do kernel.

## Comandos

```sh
./scripts/start-vm.sh
./scripts/stop-vm.sh
./scripts/setup-vm.sh
```

## GitHub Actions

O workflow `.github/workflows/build.yml` compila o APK e publica o APK e os scripts como artefatos. Para publicar uma Release, crie uma tag `v1.0.0` e envie-a:

```sh
git tag v1.0.0
git push origin v1.0.0
```

Para executar manualmente: GitHub → Actions → Android Build → Run workflow.

## Build local do APK

Requisitos: JDK 17 e Gradle 8.7+.

```sh
gradle assembleDebug
```

APK:
`app/build/outputs/apk/debug/app-debug.apk`

## Limitações técnicas

- O Android não oferece KVM utilizável por este projeto; QEMU usa TCG.
- 64 GB de RAM é apenas um limite configurável, não uma promessa. O script recusa iniciar se a RAM solicitada ultrapassar o limite conservador configurado.
- A imagem é Debian ARM64 cloud. O sistema é um PC Linux virtualizado, não um Windows virtual.
- O APK não instala Termux nem concede permissões automaticamente.
- QEMU em segundo plano pode ser encerrado pelo gerenciamento de bateria do Android. Desative a otimização de bateria para Termux se necessário.

## Licença

MIT. Consulte `LICENSE`.
