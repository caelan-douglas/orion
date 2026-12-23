<img src="data/~sourcefiles/logo_6x.png" width="50%" height="auto" style="image-rendering: pixelated;">

## About
Open-source online co-op dogfighting game! :)


This is a project I started a while back, but never got around to finishing. So, here's hoping I can make it something fun! You can play online at https://orion.caeland.ca/ (assuming the server is up which it's probably not.)

No AI was used to make this game.

TODO: add local server host steps...

Inspired by the likes of Star Fox, Spyro 1/2/3, and Parking Garage Rally Circuit.

## Exporting

The project uses a custom web export template with some Godot features removed to reduce the size of the wasm. The profile is under `data/export_templates/comp_profile.gdbuild`. You can make your own copy of this template by downloading the Godot source code for your version and following this guide:
https://docs.godotengine.org/en/stable/engine_details/development/compiling/compiling_for_web.html

Then just pass the profile's path in: `scons platform=web target=template_release build_profile=/path/to/profile.gdbuild`

(you need emscripten, on macOS you can just `brew install emscripten`.)

You can then just take the release export template zip, rename it `web_release.zip` and put it in your export templates folder.
