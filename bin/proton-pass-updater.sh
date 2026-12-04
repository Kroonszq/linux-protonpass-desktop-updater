#!/bin/bash

FILE_NAME="update.sh"
DEBUG=true

source functions.sh
source lib/version.sh
source lib/download.sh

main(){

  
  local installed_version # For some reason local swallows the error message if i define it directly
  local latest_stable_release

  # Check what version currently is installed on the machine
  installed_version=$(installed_version_number)
  if [ $? -ne 0 ]; then
    echo "Error something went wrong retrieving installed version number"
    exit 1
  fi
  installed_version=$(echo $installed_version | tr -d ".\"")

  local temp_dir=$(mktemp -d)
  local temp_file=$(mktemp -p $temp_dir)

  # Download the versions from proton
  download_versions "$temp_file"
  if [ $? -ne 0 ]; then
    echo "Something went wrong downloading all versions file"
  fi

  # Extract the latest stable version from the json file
  latest_stable_release=$(extract_latest_stable_release "$temp_file")
  if [ $? -ne 0 ]; then
    echo "Something went wrong while extracting latest stable release"
  fi

  # Retrieve the version number from the latest stable release object
  local latest_release_version_number
  latest_release_version_number=$(extract_version_number "$latest_stable_release")
  if [ $? -ne 0 ]; then
    echo "Something went wrong while trying to extract version number from latest stable release"
  fi

  # Compare the latests version number with the installed version number
  if [ "$latest_release_version_number" -lt "$installed_version" ]; then
    echo "Er is GEEN nieuwere versie beschikbaar!"
    exit
  fi

  echo "Er is een nieuwe versie beschikbaar :)"

  local distro_download
  distro_download=$(extract_distro_specific_download "$latest_stable_release" ".deb (Ubuntu/Debian)")
  if [ $? -ne 0 ]; then
    echo "Something went wrong while trying to extract distro specific installation"
  fi
  

  echo $(echo "$distro_download" | jq '.')









}

main "$@"

exit








# Fetch json
if [ "$DEBUG" = true ]; then echo "DEBUG: Downloading versions..."; fi
curl -s  https://proton.me/download/PassDesktop/linux/x64/version.json > $temp_file
if [ $? -eq 0 ]; then
  if [ "$DEBUG" = true ]; then echo "DEBUG: Successfully downloaded version to > $temp_file"; fi
else
  echo "ERROR: Something went wrong downloading version to > $temp_file";
  exit
fi


latest_release=$(latest_stable_release "$temp_file")

echo "$latest_release"

exit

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

