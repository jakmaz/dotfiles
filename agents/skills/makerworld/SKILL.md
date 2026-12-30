---
name: makerworld
description: Create Jakub’s branded MakerWorld covers, gallery renders and assembly videos for 3D prints. Use when preparing model listings or matching the Cedar, Glance, Corne Case or Tenting Stand style.
---

Look in `~/Documents/3d-printing`. Start with `studio/covers.jpg`, `studio/assembly.jpg` and the closest model’s `media/`. Its `source/` contains editable examples. Cedar shows a simple mechanism, Corne Case a two-tone finish, Tenting Stand a pair, and Glance a full assembly from laid-out parts.

- Render the actual CAD with soft contact shadows and a light neutral background. Give the silhouette room. For covers, compose landscape and portrait separately. Keep the Geist name and short descriptor at top left and the small JM mark at bottom left. Judge the result at thumbnail size.
- Let the product choose the gallery. Show what a maker needs to see, such as a moving detail, fit, internals or color options.
- For video, favor one smooth looping shot under 30 seconds. Follow the real assembly order and insertion directions. Keep captions quiet and use a state label when it clarifies the action.

Work in a temporary directory. With `root=~/Documents/3d-printing`, these are starting points to adapt.

```sh
bun "$root/cedar/source/render.ts" studio 3200
bun "$root/studio/cover.ts" studio-3200.png Cedar "Refillable car air freshener" cover.png 210 305
bun "$root/glance/source/motion.ts" proof 0 75 250
zsh "$root/studio/movie.sh" "$root/glance/source/motion.ts" assembly.mp4
```

Use `studio-app 2400` for portrait. The last two cover arguments optionally tune title size and subtitle position. The scripts use Bun, ImageMagick, local Geist fonts and FFmpeg. Keep final media together and save the editable scene with the model.
