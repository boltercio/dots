#!/bin/bash

# ┌─┐┬ ┬┌┬┐┌─┐┌─┐┌─┐┌┬┐┬ ┬┌─┐ #     Writen by: boltercio
# ├─┤│ │ │ │ │└─┐├┤  │ │ │├─┘ #     Url: https://github.com/boltercio
# ┴ ┴└─┘ ┴ └─┘└─┘└─┘ ┴ └─┘┴   #     

### ---------- Colors ---------- ###
green="\e[0;32m\033[1m"           # Correct message
red="\e[0;31m\033[1m"             # Failed message
blue="\e[0;34m\033[1m"            # Normal message
yellow="\e[0;33m\033[1m"          # Warning message
purple="\e[0;35m\033[1m"          # Resalto de variable
turquoise="\e[0;36m\033[1m"
gray="\e[0;37m\033[1m"            # Color normal
end="\033[0m\e[0m"                # Final de color

### ---------- Basic functions ---------- ###
trap ctrl_c INT

function ctrl_c(){
    echo -e "${Red}[!]${gray} Saliendo...${end}\n"
    tput cnorm
    exit 0
}

function logo() {
# Letra "Calvin S" de https://www.freetool.dev/es/generador-de-letras-ascii
clear
echo -e "
${gray}┌─┐┬  ┌─┐┌┬┐┌─┐┌─┐┌─┐┬─┐┌┬┐┌─┐┬─┐  ┌─┐┌┬┐${end}
${gray}├─┘│  ├─┤ │ ├─┤├┤ │ │├┬┘│││├─┤├┬┘  │   │ ${end}
${gray}┴  ┴─┘┴ ┴ ┴ ┴ ┴└  └─┘┴└─┴ ┴┴ ┴┴└─  └─┘ ┴ ${end}
                        ${turquoise}By Boltercio${end}

"
}

### ---------- Instalando paquetes ---------- ###

echo -e "${green}[+]${gray} Actualziando repositorios...${end}"
sudo apt update &>/dev/null
sudo apt full-upgrade -qq -y &>/dev/null

function package_install() {
    paquete=$1
    if dpkg -s $paquete &>/dev/null; then
        echo -e "${green}[+]${gray} El paquete ${purple}$paquete${gray} ya está instalado.${end}"
    else
        echo -e "${green}[+]${gray} Instalando paquete ${purple}$paquete${gray}...${end}"
        sudo apt install -qq $paquete -y &>/dev/null
        if [ $? -eq 0 ]; then
            echo -e "${green}[+]${gray} Paquete ${purple}$paquete${gray} instalado correctamente.${end}"
        else
            echo -e "${red}[!]${gray} Error al instalar el paquete ${purple}$paquete${end}"
        fi
    fi
    sleep 0.5
}

logo
echo -e "${green}[+]${gray} Instalando paquetes necesarios...${end}"
paquetes=(zsh eza bat git wget unzip lsb-release python3)

for paquete in "${paquetes[@]}"; do
    package_install $paquete
done
sleep 2

# mover plugins zsh / clonar zsh-history-substring-search
echo -e "${green}[+]${gray} Instalando zsh y sus plugins.${end}"
if [ ! -f /usr/share/zsh/plugins ]; then 
    sudo mkdir -p /usr/share/zsh/plugins
fi

# descargando repositorio
git clone https://github.com/boltercio/dots

sudo apt install zsh zsh-autosuggestions zsh-syntax-highlighting -y &>/dev/null
git clone https://github.com/zsh-users/zsh-history-substring-search.git &>/dev/null
sudo mv zsh-* /usr/share/zsh/plugins/
sudo mv /usr/share/zsh-* /usr/share/zsh/plugins/

# copiar directorios de configuracion
if [ -d dots ]; then
    cd dots
fi
echo -e "${green}[+]${gray} Copiando configuraciones.${end}"
cp home/.zshrc-ct $HOME/.zshrc
if [ ! -f $HOME/.config ]; then 
    mkdir -p $HOME/.config
fi
cp -r config/zsh $HOME/.config/

# Instalando fuentes
echo -e "${green}[+]${gray} Instalando fuentes.${end}"
mkdir -p /tmp/fonts
wget -q --show-progress https://github.com/ryanoasis/nerd-fonts/releases/download/v3.0.2/Hack.zip -O /tmp/fonts/Hack.zip &>/dev/null
unzip -q /tmp/fonts/Hack.zip -d /tmp/fonts
rm -rf /tmp/fonts/*.md 
wget -q --show-progress https://github.com/ryanoasis/nerd-fonts/releases/download/v3.0.2/JetBrainsMono.zip -O /tmp/fonts/JetBrainsMono.zip &>/dev/null
unzip -q /tmp/fonts/JetBrainsMono.zip -d /tmp/fonts
rm -rf /tmp/fonts/*.md
mkdir -p ~/.local/share/fonts
mv -f /tmp/fonts/*.ttf ~/.local/share/fonts/
rm -rf /tmp/fonts
fc-cache -fv &>/dev/null

# Instalando npm y neovim
echo -e "${green}[+]${gray} Instalando Neovim...${end}"
sudo apt install npm -y &>/dev/null
cp -r config/nvim $HOME/.config/
wget https://github.com/neovim/neovim/releases/download/nightly/nvim-linux-arm64.tar.gz &>/dev/null
tar -zxf nvim-linux-arm64.tar.gz
sudo mv nvim-linux-arm64 /opt/nvim
sudo ln -s /opt/nvim/bin/nvim /usr/bin/nvim
rm -rf nvim-linux-arm64.tar.gz
if [ $(pwd) -ne $HOME ]; then
    cd $HOME
fi

# Eliminando directorio descargado
echo -e "${yellow}[!]${gray} Quieres eliminar el respositorio descargado?? ${turquoise}[Y/n]${end}"
read option
case $option in
    Y|y)
        echo -e "${green}[+]${gray} Eliminando repositorio descargado.${end}"
        cd $HOME
        rm -rf dots ;;
    N|n)
	echo -e "${green}[+]${gray} No se ha eliminado el repositorio...${end}"
	sleep 2 ;;
    *)
	echo -e "${yellow}[!]${gray} Opcion no valida, selecciona Y o N.${end}" ;;
esac

# deshabilitando configuracion automatica de red
echo -e "${green}[+]${gray} Parando configuracion automatica de red.${end}"
sudo systemctl stop systemd-networkd &>/dev/null
sudo systemctl disable systemd-networkd &>/dev/null
sudo systemctl mask systemd-networkd &>/dev/null
sudo systemctl enable networking
sudo systemctl start networking

# Cambiando shell por defecto
echo -e "${green}[+]${gray} Cambiando shell por defecto.${end}" 
chsh -s $(which zsh)

echo -e "${green}[+]${gray} Reiniciando equipo. presiona [Ctrl+C] para cancelar"
sleep 10
sudo reboot 
