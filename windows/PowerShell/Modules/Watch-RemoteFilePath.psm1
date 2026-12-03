<# 
   Created by   ::  Adam Bobbie
   
   Created on   ::  2021-07-02 (2nd July 2021)

   Modified on  ::  2026-11-29

   Modification notes ::  1. Renamed from "test-if-exe-exists" to watch-remotefilepath
                          
                          2. Parameterized the remote hostname and filepath, replacing
                          original interactive hostname prompt and hardcoded path
                          
                          3. Extended functionality to support monitoring specific files
                             including wildcard file patterns and directories
                             
                          4. General cleanup and removal of unused variables
                          
   
   Version      ::  2.0

   Description  ::  This function will monitor a specific file, wildcard pattern, or directory
                    on a remote Windows machine using a UNC (\\hostname\C$) path. 
                    
                    Checks occur every 45 seconds until the specified path no longer exists or no
                    matching files are found. 
                    
                    Originally developed in 2021 to assist with repair and removal of stubborn
                    Kaspersky endpoint installs where the kavremover progress would be sped up if the 
                    directory where the kav.exe was located was refreshed either manually or by reloading
                    the directory through PowerShell.
                    
                    This function can be loaded directly into a PowerShell session or executed through
                    PowerShell ISE.

                    This function will require appropriate permissions and network connectivity to access
                    the remote share.

   Limitations  ::  An inaccessible remote machine or network share may cause test-path to return false. 
                    This function does not independently verify network connectivity, or that software has
                    been uninstalled.

   
   Example      ::  Watch-RemoteFilePath -remotemachine PC001 -filepath 'C$\Program Files (x86)\Kaspersky Lab\Kaspersky Endpoint Security for Windows\kav.exe'

   Example      ::  Watch-RemoteFilePath -remotemachine PC001 -filepath 'C$\Program Files (x86)\Kaspersky Lab\Kaspersky Endpoint Security for Windows\*.exe'

   Example      ::  Watch-RemoteFilePath -remotemachine PC001 -filepath 'C$\Program Files (x86)\Kaspersky Lab\Kaspersky Endpoint Security for Windows'
#>

function Watch-RemoteFilePath
{
    param (
        [Parameter(Mandatory=$true)]
        [string]$remotemachine,

        [Parameter(Mandatory=$true)]
        [string]$filepath
    )

    while (Test-Path "\\$remotemachine\$filepath")
    {
        Write-Host "There are still files or directories matching $filepath on $remotemachine" -ForegroundColor Yellow
        write-host "Will check again in 45 seconds"
        Start-Sleep -Seconds 45 #so as not to check every time the test-path ends and generating unnecessary traffic.
    }
    Write-Host "There are no files or directories matching $filepath on $remotemachine" -ForegroundColor Green #this line only prints once the files are gone. as it means that the while loop is done
}
