# Workshop

Both wallpapers use the same 16 scenes at 3840 × 2400. Use **Workshop-Solar.heic** for a day that shifts with the seasons. Choose **Workshop-Clock.heic** for a predictable schedule in local time. Each works on its own.

## Set the wallpaper

1. In Finder, keep your preferred HEIC somewhere permanent, such as Pictures.
2. In **System Settings → Wallpaper**, drag the HEIC onto the wallpaper thumbnail at the top. You can also use **Your Photos → Add Photo → Choose File**. [Apple’s wallpaper guide](https://support.apple.com/en-ie/guide/mac-help/mchlp3013/27/mac/27)
3. Choose **Dynamic** if macOS offers a style menu. The light still shows the sunlit workbench and the dark still shows the lamp-only night scene.

If you see one picture all day, first select a built-in dynamic wallpaper, set its style to **Dynamic**, then apply your HEIC again. [Equinox troubleshooting](https://github.com/rlxone/Equinox#faq)

**Workshop-Preview.mp4** is a 20-second time-lapse with fades between the decoded images. The desktop itself changes in stages throughout the day. The HEIC contains all the scenes and timing data. No helper app is needed.

## Lighting schedule

The clock times below are local. The solar version uses the sun’s height above or below the horizon for the morning and afternoon separately. A negative angle means the sun is below the horizon. On short winter days the sun may never reach the brightest scenes. [How solar and clock selection were tested on macOS 27](https://github.com/BiAksoy/aerial-dynamic-wallpaper/blob/main/docs/solar-selection.md)

| Scene | Clock start | Solar transition |
|---|---|---|
| Lamplight | 12:00 AM | Continues overnight |
| First light | 5:00 AM | Rising past −11° |
| Predawn | 5:40 AM | Rising past −6.5° |
| Sunrise | 6:15 AM | Rising past −0.8° |
| First rays | 6:50 AM | Rising past 3.5° |
| Early morning | 7:30 AM | Rising past 8° |
| Morning | 9:00 AM | Rising past 15° |
| Late morning | 10:30 AM | Rising past 25° |
| High sun | 12:00 PM | Rising past 36° |
| Early afternoon | 1:30 PM | Falling past 36° |
| Afternoon | 3:00 PM | Falling past 25° |
| Golden hour | 4:45 PM | Falling past 14° |
| Sunset | 5:50 PM | Falling past 4° |
| Afterglow | 6:15 PM | Falling past −0.8° |
| Blue hour | 6:45 PM | Falling past −4° |
| Last light | 7:15 PM | Falling past −7.5° |
| Lamplight | 8:00 PM | Falling past −12° |

## Artwork and prompts

The built-in image generation tool relit the supplied 1586 × 992 workshop illustration. The edits were aligned, color balanced, blended for intermediate lighting, and upscaled to 3840 × 2400 before encoding with Apple ImageIO. Small variations in the grain, foliage and fine lines remain between scenes.

Each of the 12 edits used the original image with the shared prompt followed by the corresponding lighting direction.

### Shared prompt

Use case: lighting-weather. Image 1 is the edit target. Produce one edge-to-edge 16:10 desktop wallpaper, highest resolution. Relight this exact vintage finely detailed woodworker's workshop drawing. It's a locked-off timelapse so keep camera/framing, all silhouettes, every single tool, the dovetail joints of the box, drawings on the paper, workbench, plane, clamp rack, lamp, cabinet, tree branches, exact mountain ridgelines and window panes at their EXACT original coordinates, pixel-perfect alignment, including the whole bottom edge and sides. Only change illumination and color. Retain the beautiful fine engraved linework, tactile finely grained colored pencil and wood texture. Enrich the sepia with restrained natural colors and cinematic depth, as a masterful hand-tinted etching for a premium Mac wallpaper. No text, people, border or new objects.

### Before sunrise

The still moment of predawn, 20 minutes before the sun breaks the horizon. Soft cool deep blue slate shades in the room. The articulated task lamp in upper right is still ON, a small, glowing incandescent bulb under its shade warmly illuminating the right cabinet, tools and worktop, some faint warm bounced light on the plans and hand plane. Soft, cool muted blue light on the left side of the room. Through the window a delicate pale pink blush at the horizon fading up into layered lavender and soft periwinkle blue sky behind dark layered ridges with morning mist hanging in the valleys. No sun disc, no rays, no sunlight on floor. Moody and dim, quiet and detailed, contrast of amber light and cool predawn silhouettes. Keep all the drawing's crisp details.

### Sunrise

Very early spring morning, first light at sunrise. One very small creamy sun just rising above the mountain ridge in the LEFT WINDOW behind thin branches, glowing apricot-pink low sky, mauve and lavender layered mountain ridges, misty valleys. Existing metal task lamp switched OFF completely, no other lights. The sun's first soft peach rays fall from left to RIGHT through the left windows, low and glancing across the room touching the central pillar, patch of floor and upper edges of the dovetail box, and the tops of curled wood shavings. Subdued, blue-gray and dusky lavender shadows contrast with the concentrated warm light. Quiet, hazy atmosphere, fine gradations of light, luminous rather than orange. Preserve every single detail and clarity of engraving. No lens flare.

### Early morning

It is a fresh, luminous early morning, one hour after sunrise. Golden yellow sunlight pouring through the double windows on the left. The sun is now above the frame, no visible sun disc. Delicate pastel blue above warm creamy luminous pale yellow along the horizon, mist still lifting between blue mountain ridges. Clearly visible sloping gold sunbeams from left to RIGHT across the room at a gentle angle with motes of illuminated sawdust. Bright bars of sun with long mullion shadows from the windows reaching across the central support, right cabinetry and paper plans on the front bench at lower right. Darker warm brown, soft slate gray shadows on left. Original existing task lamp is OFF with dark underside. Amber glints on metal. Retain exceptional sharp detail of the drawing.

### Morning

Late morning on a clear day, lamp completely OFF (dark metal shade, no glow on wall). Beautiful rich natural daylight pouring from the double window on the left, pale soft blue sky and hazy layers of muted slate-blue mountains and soft sage trees framed within panes. Brilliant buttery sunlight streaming at a diagonal from the left windows down and to the RIGHT across the room, a few delicate visible shafts of illuminated fine sawdust in air, bright crisp angled windowpane light and shadows on the floor, skimming the box rims, kissing the bench and worktop. A balance of luminous pale warm honey and walnut timber grains, warm ivory paper, aged iron and muted cool smoky blue-gray recesses, softly shaded rafters, subtle muted russet plaid. Distinguished contrast, natural restrained colors, vibrant lit surfaces, quiet realistic shadows. Take care to keep incredible crispness of original illustration. Do not put a sun disk in the window.

### High sun

Midday with the sun at its highest and strongest. Beautiful natural airy light flooding the room through the windows, distinct shafts of dazzling pale sunlight streaming almost VERTICALLY downward from the double windows onto the little back bench just BELOW the windows and two foreshortened rectangles with mullion shadows on the floor behind the box. The tabletop and box are lit by softer bounced light from the sky. Beautiful rich NATURAL COLORS of warm medium honey oak, pale ivory paper, deep blue-gray forged iron table saw and plane, red ochre plaid flannel, dark walnut beams and rafters. Restraint with color but definite full color. Cool sculpted deep shadows on the wall and the cabinet. Unlit, dark metal task lamp OFF with no glow. Lovely clear bright blue sky with a few soft white clouds, muted green trees, blue mountain ridges bathed in sunlight. Keep original finely engraved illustration with every delicate mark visible. No sun disk, no artificial light.

### Soft daylight for the noon blend

It is a bright, clear, sunny day at high noon. Bright soft natural skylight floods the workshop from the windows. Under the high sun a short patch of bright sunshine falls on the floor directly below and close to the windows, with dappled shadow. The existing metal task lamp at upper right is completely OFF, dark underside. Balanced daylight, no hot glare, no rays in the air, neutral color temperature, clear and light-filled, beautiful bright ivory-colored paper and sanded blond maple, soft muted walnut brown timbers, a faint touch of russet in the flannel, smoky cool charcoal cast iron and silvery edges. Delicate blue sky with a few puffy white clouds, blue atmospheric mountain layers, distant soft sage-green tree canopies outside the window. Preserve the original beautiful detailed old-fashioned engraving illustration with very finely shaded graphite lines, every detail crystal clear, no blur.

### Afternoon

Sunny mid-afternoon. The sun is high over the RIGHT of the windows and out of sight. Beautiful neutral daylight with shafts of creamy yellow sunlight slanting diagonally DOWN AND TO THE LEFT (from the upper right to bottom left ↙ actually down-left), crossing from the glass onto the dark iron table saw at LEFT, the left floor just behind the saw and back bench. Sunny highlights on left side of workbench and bright rim of dovetail box. Right cabinet in soft cool open shade, flannel a faded russet plaid. Layered blue mountain ridges and sage tree foliage under soft blue sky with a few delicate white clouds. The existing metal lamp fully OFF, dark underneath, no glow. Rich but restrained natural color. Preserve crisp linework of the engraving and all woodgrain.

### Golden hour

At golden hour, about 40 min before sunset, the sun is just above the right edge of the windows and out of view. A strong shaft of warm honey-colored light falls diagonally down LEFT from the RIGHT window to the table saw, illuminating floating motes of sawdust. Bright gold sun from right window with distinct diagonal shadows of window grid raking across the left half of the workbench, lighting up the iron saw, wooden mallet and wood shavings. Honey-colored wood grain, quiet slate blue shadows on tool cabinet to the right. A muted golden peach sky with wisps of cloud, hazy blue mountains and olive trees. Original task lamp is OFF, unlit dark metal shade. No sun disk. No flare, no additional light sources. Rich contrast and preserve crisp linework.

### Sunset

Final moments of a breathtaking sunset over the mountain ridges, deep amber and subtle coral clouds, a small brilliant setting sun just peeking above the mountain ridgeline through the RIGHT of the two windows. The existing task lamp is switched OFF, unlit dark metal. Long warm orange-gold rays of low-angle evening sunlight streaming LEFTWARDS towards the viewer from the bright window, raking from right to lower LEFT over the table saw, floor and foreground workbench. Rich luminous warm rim light on the edges of the open box, fine suspended sawdust catching some light in the air. Deep, very soft slate indigo cool shadows in the rest of the workshop, right side and cabinet in shadow. Dramatic warm/cool chiaroscuro and cinematic range. Keep the lovely crisp engraved pencil details. No lens flares or artificial streaks.

### Afterglow

About 10 minutes AFTER the sun has set and disappeared behind the mountains. A glorious fiery apricot and rose sky, a few coral clouds fading up to muted dusty periwinkle sky over darkening layers of indigo mountain ridges through window. The workshop FALLS INTO SHADOW, the only warm indoor illumination coming from the existing task lamp which has just been turned ON, casting light down onto tool rack, wall cabinet, bank of drawers, a little warm reflection on plane and paper. Left half of the room is dim dusty violet-blue shadow with some last soft pink reflected light from the sky on the box rim and the saw. Rich color, elegant and very crisp detailed engraved shading. No sun disc, no rays or patches of sunlight on the floor.

### Blue hour

Quiet blue hour 25 minutes after sunset, the last trace of coral-pink at the horizon over layers of deep purple mountains visible through the double windows, gradient to deep cobalt twilight sky. No sun, no direct light through windows. The original articulated task lamp at upper right is ON. A warm tungsten glow falls from its little metal shade onto tool cabinet, handles, worktop and bank of drawers on right, gently reflected on the foreground plan and metal plane. Cool, deep Prussian blue shadows and faint violet ambient on the left. Dark rafters. Warm / cool contrast. No other lights. Very crisp fine linework.

### Lamplight

Deep midnight. The existing articulated task lamp at upper right is the ONLY light source. Its little shade opening is white-hot and casts a concentrated warm amber pool of light spilling softly onto the right tool cabinet, handles, tabletop and nearby bank of drawers, picking up glints of brass, and a much fainter soft amber reflection across the paper plan, top edges of box and plane in foreground. Compelling low-key chiaroscuro. Shadows fade into rich, very dark ink and indigo-black. Left half and rafters dark, still able to make out the joinery if you look. Through both windows almost-black mountains silhouetted beneath a dark midnight blue sky with a few tiny pinprick stars. No moon, no light from the window, no sunlight or patches of sun on floor. No other lights. No hard fake triangular spotlight. Quiet intimate late-night atmosphere.
