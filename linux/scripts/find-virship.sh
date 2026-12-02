#!/usr/bin/env bash
# Created by: Adam Bobbie
# Created on: 2026-11-30
# github.com/bobbienet

# Description: this utility can be called from the shell to obtain the IP address of local vms running in qemu/kvm
# this was to address the virsh domifaddr <vm-name> command not displaying the correct IP all the time

# Usage: chmod this and either add to your path (and remove the .sh) or just leave it in a folder for other utilities and add that
# utilities folder to the path
# to call it:
# find-virship <vm-name>
# find-virship --all
# find-virship -vm (OR) -name <vm-name>

# define the function
find-virship() {
        # setup the variables to be local and only exist inside this function, name is blank and the all flag is 0 for off and 1 for on
        local name="" all=0

        # loop while there are arguments left to parse $# is the number of args remaining
        while [ $# -gt 0 ]; do
                #create a case and check if all is present and if so set all to enabled
                case "$1" in
                        --all) all=1 ;;
                        #if -vm or -name is provided, the next argument is treated as the vm name 'shift' skips past it
                        -vm|-name) name="$2"; shift ;;
                        #anything else is treated as the vm name directly
                        *) name="$1" ;;
                esac #end of case
                shift # remove the argument handled so that $1 becomes the next one
        done # end of while loop

        # [ -z "$name" ] = is name empty? if --all is off and no name was given print usage
        # && means only run the next part if previous part was true (if x is true then proceed to y )
        [ $all -eq 0 ] && [ -z "$name" ] && { echo "Usage: find-virship <vm> | -vm|-name <vm> | --all"; return 1; }

        #get list of either all vms or just the specified,
        local vms
        if [ $all -eq 1 ]; then vms=$(virsh list --name --all); else vms=$name; fi

        #declare loop variables: current vm, it's mac address, and it's ip
        local vm mac ip

        for vm in $vms; do
                # virsh domiflist "$vm" prints vms network interface table
                # pipe to send to awk
                # nr2 in awk skips first 2 lines as those are headers and artwork
                # $NF is the last column of the line which is mac, the ~ /:/ checks if it contains :
                for mac in $(virsh domiflist "$vm" | awk 'NR>2 && $NF ~ /:/ {print $NF}'); do

                        # ip neigh is arp search, grep -i gets mac in case insensitive,
                        # awk print $1 keeps only first column of the returned result which is the ip
                        # paste -sd, joins the multiple lines separated by commas if there are more than one
                        ip=$(ip neigh | grep -i "$mac" | awk '{print $1}' | paste -sd, -)

                        # if all is provided print the vm name, mac and ip, otherwise just provide the ip
                        # ${ip:-unknown} is for if the value of the ip is unknown then print unknown
                        # if X and Y are true then do that, otherwise just do the last part of ||
                        [ $all -eq 1 ] && echo "$vm $mac ${ip:-unknown}" || echo "${ip:-unknown}"
                done
        done
}

#allows being called as a script

find-virship "$@"
