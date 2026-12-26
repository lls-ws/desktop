#!/bin/sh
# Script to configure SDDM on Lubuntu Desktop
#
# Autor: Leandro Luiz
# email: lls.homeoffice@gmail.com

PATH=.:$(dirname $0):$PATH
. lib/update.lib		|| exit 1

check_root "$1"

sddm_conf()
{
	
	echo "Configure ${FILE_SET}..."
	
	update_file "${FILE_SET}" "/${DIR_ETC}" "${DIR_ETC}"
	
	util_show
	
	sddm_install
	
}

sddm_install()
{

	echo "Install GraphicalEffects"

	sudo apt install -y qml6-module-qt5compat-graphicaleffects qml6-module-qtquick-virtualkeyboard

	echo "Test SDDM"

	sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/sddm-slice
	
}

FILE_SET="sddm.conf"
DIR_ETC="etc"

case "$1" in
	conf)
		sddm_conf
		;;
	install)
		sddm_install
		;;
	show)
		util_show
		;;
	*)
		echo "Use: $0 {conf|install|show}"
		exit 1
		;;
esac
