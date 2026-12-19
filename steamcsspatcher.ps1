# Needed for message boxes
Add-Type -AssemblyName PresentationFramework

# 32 and 64 bit reg paths
$regpaths = @(
    'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam',
    'HKLM:\SOFTWARE\Valve\Steam'
)

# test both, break if success
$steamPath = foreach ($path in $regpaths) {
    if (Test-Path $path) {
        Get-ItemPropertyValue -Path $path -Name 'InstallPath' -ErrorAction SilentlyContinue
        break
    }
}

#hurray
Write-Host('Steam: '+ $steamPath)

# Path to your Steam css directory, and the css filename
$css_path = $steampath + "\steamui\css"
Write-Host('Steam CSS: '+ $css_path)

$css_name = "chunk~5ad53110ba.css"

#
# Get the file contents
if (Test-Path $css_path\$css_name) {
  $css_input = Get-Content -Raw $css_path\$css_name
  #
  # Text to replace and replacement text, do not remove spaces!
  $str_whatsnew = ".txLryFC2Jig-{box-sizing:border-box;padding-top:16px;padding-bottom:0;background-image:linear-gradient(#2d333c 20%,#171d25 100%);height:324px;padding-inline:24px 16px;position:relative;overflow:hidden}"
  $str_nowhatsnew = ".txLryFC2Jig-{display:none !important;                                                                                                                                                                  }"
  $str_addshelf = ".E7wIk29vQGI-{box-sizing:border-box;color:#a9a9a9;display:flex}"
  $str_noaddshelf = ".E7wIk29vQGI-{display:none !important;                        }"
  $str_leftcolumn = ".uht8-6ZJUF0-{flex-direction:row;flex-shrink:0;width:272px;min-width:256px;max-width:min(50%,100% - 400px);display:flex;position:relative}"
  $str_noleftcolumn = ".uht8-6ZJUF0-{flex-direction:row;flex-shrink:0;width:272px;min-width:256px;max-width:min(50%,100% - 400px);display:none;position:relative}"
  #
  # Perform the replacements, if needed
  if ($css_input.Contains($str_whatsnew)) {
    #
    # Remove the last Replace() here if you want the left column
    $css_output = $css_input.Replace($str_whatsnew,$str_nowhatsnew).Replace($str_addshelf,$str_noaddshelf).Replace($str_leftcolumn,$str_noleftcolumn)
    #
    # Backup the original file and write the new one
    Move-Item $css_path\$css_name $css_path\$css_name.backup -Force
    Set-Content $css_path\$css_name -NoNewline -Value $css_output
    [System.Windows.MessageBox]::Show($css_name+" patched successfully, What's New removed.","Steam CSS Patcher")
  } else {
    [System.Windows.MessageBox]::Show($css_name+" already patched, or strings have changed.","Steam CSS Patcher")
  }
} else {
  [System.Windows.MessageBox]::Show($css_name+" not found. css name may have changed.","Steam CSS Patcher")
}

