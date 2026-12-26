#!/bin/sh
# Script to Create and configure new user
#
# Autor: Leandro Luiz
# email: lls.homeoffice@gmail.com

PATH=.:$(dirname "$0"):$PATH
. lib/update.lib		|| exit 1

check_root "$1"

user_new()
{

	echo "Script to Create and configure new user: ${NEW_USER}"

	sudo adduser "${NEW_USER}"

	for grp in audio video plugdev netdev cdrom dip lpadmin users; do
		if getent group "${grp}" > /dev/null 2>&1; then
			sudo usermod -aG "${grp}" "${NEW_USER}"
		fi
	done

	id "${NEW_USER}"

}

user_icon()
{

	echo "Update Face Icon: ${NEW_USER}"

	sudo mv "/tmp/${NEW_USER}.jpeg" "/usr/share/sddm/faces/${NEW_USER}.face.icon"

	sudo convert "/usr/share/sddm/faces/${NEW_USER}.face.icon" -resize 256x256^ -gravity center -extent 256x256 "PNG32:/usr/share/sddm/faces/${NEW_USER}.face.icon"

	sudo chmod -v 644 "/usr/share/sddm/faces/${NEW_USER}.face.icon"

	sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/sddm-slice

}

user_theme()
{

	echo "Configure Dark Mode Theme: ${NEW_USER}"

	USER_HOME="/home/${NEW_USER}"

	sudo mkdir -pv \
		"${USER_HOME}/.config/gtk-3.0" \
		"${USER_HOME}/.config/Kvantum"

	# LXQt appearance settings (Qt style, toolbar icon size, single click, icons, LXQt theme, cursor)
	sudo cp -rf config/lxqt "${USER_HOME}/.config/"
	
	# Kvantum dark config
	sudo cp -fv config/Kvantum/kvantum.kvconfig "${USER_HOME}/.config/Kvantum/"

	# GTK 3 config (Adwaita-dark, Papirus-Dark, breeze_cursors 48)
	sudo cp -fv config/gtk-3.0/settings.ini "${USER_HOME}/.config/gtk-3.0/"

	# GTK 2 config (Adwaita-dark, Papirus-Dark, breeze_cursors 48)
	sudo tee "${USER_HOME}/.gtkrc-2.0" > /dev/null <<'EOF'
gtk-theme-name="Adwaita-dark"
gtk-icon-theme-name="Papirus-Dark"
gtk-font-name="Ubuntu 20"
gtk-menu-images=1
gtk-button-images=1
gtk-toolbar-style=GTK_TOOLBAR_ICONS
gtk-cursor-theme-name="breeze_cursors"
gtk-cursor-theme-size=48
EOF

	sudo chown -Rv "${NEW_USER}:${NEW_USER}" \
		"${USER_HOME}/.config/lxqt" \
		"${USER_HOME}/.config/gtk-3.0" \
		"${USER_HOME}/.config/Kvantum" \
		"${USER_HOME}/.gtkrc-2.0"

}

user_profile()
{

	USER_HOME="/home/${NEW_USER}"

	sudo mkdir -pv \
		"${USER_HOME}/.config/gtk-3.0" \
		"${USER_HOME}/.config/Kvantum" \
		"${USER_HOME}/.config/openbox" \
		"${USER_HOME}/.config/autostart"

	user_theme
	
	# Point LXQt main menu to /home/${NEW_USER}/.config/lxqt/lxqt-${NEW_USER}.menu
	sudo tee "${USER_HOME}/.config/lxqt/panel.conf" > /dev/null <<EOF
[mainmenu]
own_menu_file=true
menu_file=${USER_HOME}/.config/lxqt/lxqt-${NEW_USER}.menu
EOF

	sudo cp -fv config/openbox/rc.xml "${USER_HOME}/.config/openbox/"

	sudo cp -fv config/Xdefaults "${USER_HOME}/.Xdefaults"

	sudo cp -fv config/autostart/Cursor.desktop "${USER_HOME}/.config/autostart/"

	sudo cp -fv config/autostart/Som.desktop "${USER_HOME}/.config/autostart/"

	sudo cp -fv /home/lls/lls_tv.desktop "${USER_HOME}/Desktop"

	sudo chown -R "${NEW_USER}:${NEW_USER}" "${USER_HOME}"
	
	sudo sed -i '/^XDG_RUNTIME_DIR=/d' /etc/environment
	
	cat /etc/environment

}

NEW_USER="$2"

if [ -z "${NEW_USER}" ]; then
	NEW_USER="anna"
fi

echo "USER: ${NEW_USER}"

case "$1" in
	new)
		user_new
		;;
	icon)
		user_icon
		;;
	theme)
		user_theme
		;;
	profile)
		user_profile
		;;
	*)
		echo "Use: $0 {new|icon|theme|profile} [username]"
		exit 1
		;;
esac
