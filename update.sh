#!/bin/bash

FILE_NAME="update.sh"
DEBUG=true

source functions.sh



# Check if proton pass is installed
if dpkg -s proton-pass | grep '^Version:' | awk '{print $2}' | tr -d ".\""; then
  echo "installed"
else
  exit "Not installed"
fi


exit


temp_dir=$(mktemp -d)
temp_file=$(mktemp -p $temp_dir)


# Fetch json
if [ "$DEBUG" = true ]; then echo "DEBUG: Downloading versions..."; fi
curl -s  https://proton.me/download/PassDesktop/linux/x64/version.json > $temp_file
if [ $? -eq 0 ]; then
  if [ "$DEBUG" = true ]; then echo "DEBUG: Successfully downloaded version to > $temp_file"; fi
else
  echo "ERROR: Something went wrong downloading version to > $temp_file";
  exit
fi


# Retrieve the latetst stable version
latest_release=$(jq '.Releases' $temp_file | jq -r 'map(select(.CategoryName | . == "Stable")) | sort_by(.Version) | reverse | [first]')
if [ $? -eq 0 || -z "$latest_release" ]; then
  echo "ERROR: Something went wrong with retrieving the latest stable object from the json"
  exit
else
  if [ "$DEBUG" = true ]; then echo "DEBUG: Successfully extracted latest stable version object: $latest_release"; fi
fi;

latest_release_version_number=$(echo $latest_release | jq '.[0].Version' | tr -d ".\"")
installed_version_number=$(dpkg -s proton-pass | grep '^Version:' | awk '{print $2}' | tr -d ".\"")

echo "$installed_version_number" 
echo "$latest_release_version_number"

if [ "$latest_release_version_number" -lt "$installed_version_number" ]; then
  echo "Er is GEEN nieuwere versie beschikbaar!"
  exit
fi


distro_download=$(echo $latest_release | jq -r '.[0].File | map(select('.Identifier' | . == ".deb (Ubuntu/Debian)"))' )


sha512_check_sum=$(echo $distro_download | jq '.[0].Sha512CheckSum')
if [ -z "$sha512_check_sum" ]; then
  echo "Could not retrieve 512 check sum"
fi

download_url=$(echo $distro_download | jq '.[0].Url')
if [ -z "$sha512_check_sum" ]; then
  echo "Could not retrieve download url"
fi

temp_file_download=$(mktemp -p $temp_dir)
wget -O "$temp_file" "$download_url"

echo $(ls $temp_dir)


echo "Er is WEL nieuwere versie beschikbaar!"


# echo $installed_version_number
# echo "${latest_release_version_number\\.}"

# Compare it with the current version installed

# If there is a difference go on

# Download the new file and move it to a tmp folder

# Verify the sha checksum

# If valid install


rm ${temp_file} rm -R ${temp_dir}

