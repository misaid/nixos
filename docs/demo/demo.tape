# Records docs/images/demo.gif: vhs docs/demo/demo.tape   (from the repo root)
# The installer is the real install.sh; the machine around it is simulated by
# docs/demo/launch.sh (sandbox) and docs/demo/shims (fake nixos-rebuild etc.).
Output docs/images/demo.gif

Set Shell bash
Set FontSize 14
Set Width 1000
Set Height 680
Set Padding 18
Set Framerate 12
Set TypingSpeed 35ms
Set Theme "TokyoNight"

# Enter the sandbox off camera.
Hide
Type "bash docs/demo/launch.sh"
Enter
Sleep 2s
Type "clear"
Enter
Sleep 500ms
Show

Type "curl -L -o /tmp/install.sh https://nix.msaid.dev"
Sleep 600ms
Enter
Sleep 1.5s
Type "sudo bash /tmp/install.sh"
Sleep 600ms
Enter

# Prompts are timed with Sleep: Wait cannot read gum's TUI redraws reliably.
Sleep 8s
Down
Sleep 800ms
Enter

Sleep 1.8s
Enter

Sleep 3s
Enter

Sleep 2.6s
Down
Sleep 900ms
Type "x"
Sleep 1.2s
Enter

Sleep 4s
Enter

Sleep 17s
Sleep 4s
Enter
Sleep 3s
