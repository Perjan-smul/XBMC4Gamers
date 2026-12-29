#!/bin/bash

FOLDER_NAME="update-files"
OUTPUT_ZIP="XBMC4Gamers-update-files.zip"
VERSION=$(cat version.txt)

red=`tput setaf 1`
green=`tput setaf 2`
yellow=`tput setaf 3`
blue=`tput setaf 4`
magenta=`tput setaf 5`
cyan=`tput setaf 6`
white=`tput setaf 7`

reset=`tput sgr0`

echo "#############################################"
echo "#"
echo "# Welcome to the ${blue}XBMC4Gamers${reset} updater script."
echo "#"
echo "# Shell script by:"
echo "#     ${blue}Dominic Hock (Subtixx)${reset}"
echo "#"
echo "# XBMC4Gamers Version:"
echo "#     ${blue}$VERSION${reset}"
echo "#"
echo "#############################################"

UPDATE_DIR="./Other/update build/updater/Update Files"

if ! command -v 7z > /dev/null; then
    echo "${red}ERROR: 7z is needed to build the update, install p7zip and try again.${reset}"
    exit 1
fi

# Stop at the first error, so an incomplete update is never packed
set -e
rm -rf "./$FOLDER_NAME" "$UPDATE_DIR" "./$OUTPUT_ZIP"

echo "${green}Building XBMC4Gamers...${reset}"

echo "${green}Copying XBMC4Gamers mod files...${reset}"

cp -a "./Mod Files" "./$FOLDER_NAME"
mkdir -p "./$FOLDER_NAME/system/SystemInfo"
cp "./changes.txt" "./$FOLDER_NAME/system/SystemInfo/changes.txt"

# These hold the settings of the user, so never overwrite them
rm -f "./$FOLDER_NAME/system/UserData/profiles.xml" "./$FOLDER_NAME/system/UserData/guisettings.xml"
find "./$FOLDER_NAME" \( -name "*.bat" -o -name "empty.file" \) -delete

echo "${green}Setting variables...${reset}"

# Update the language files
for i in "./$FOLDER_NAME/skins/Profile/language"/*/strings.po
do
    sed -i -e "s/XBMC4Gamers 0\.0\.000/XBMC4Gamers Stable Build $VERSION/g" \
        -e "s|XBMC4Gamers datetime|[CR]Stable Build $VERSION: $(date '+%d/%m/%Y - %H:%M')|g" \
        -e "s/build type/Stable_Build/g" "$i"
done

mkdir -p "./$FOLDER_NAME/skins/Add User/language"
cp -a "./$FOLDER_NAME/skins/Profile/language/." "./$FOLDER_NAME/skins/Add User/language/"

# Create zip file
echo "${green}Creating zip file...${reset}"

mkdir -p "$UPDATE_DIR"
(cd "./$FOLDER_NAME" && 7z a -tzip -mx=7 -y "../$UPDATE_DIR/update-files.zip" * > /dev/null)

# The updater on the Xbox refuses an update without this hash
md5sum "$UPDATE_DIR/update-files.zip" | cut -d " " -f 1 > "$UPDATE_DIR/md5hash.bin"

(cd "./Other/update build" && 7z a -tzip -mx=7 -y "../../$OUTPUT_ZIP" * > /dev/null)

rm -r "$UPDATE_DIR" "./$FOLDER_NAME"

echo "${green}Done!${reset}"
