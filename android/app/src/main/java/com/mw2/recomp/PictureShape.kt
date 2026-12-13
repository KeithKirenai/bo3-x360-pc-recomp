package com.mw2.recomp

/**
 * Settings, Graphics, Advanced, "Picture shape", as a run is given it
 * (docs/gameplay.md#picture-shape).
 *
 * 16:9 is the console's picture and the default. 4:3 is the game's own 4:3
 * mode: the runtime tells the title the TV is not widescreen
 * (MW2_PICTURE_43, runtime/render_size.cpp), so its menus and HUD are laid out
 * for 4:3 and its field of view is the 4:3 one, and shows the picture at 4:3
 * between black bars at the sides. The switch is read when the game starts.
 */
object PictureShape {
    const val NAME = "MW2_PICTURE_43"

    /** The console's 16:9: the default. */
    const val WIDE = 0

    /** The 4:3 mode, pillarboxed. */
    const val FOUR_THREE = 1

    // The Screen setting (Settings, Graphics; the in-game menu) as one control
    // over the two things it combines: the picture's shape and whether the
    // picture is fitted to the screen or stretched to fill it. mode = shape * 2
    // + fill, so each stop reads as the pair it is and nothing new is stored:
    // Prefs.screenMode is a view over pictureShape and fillScreen, which is what
    // the runtime (MW2_PICTURE_43) and the surface sizing already read.

    /** 16:9, fitted to the screen between black bars as the shapes need. The default. */
    const val SCREEN_WIDE_FIT = 0

    /** 16:9, stretched to the edges of the screen. */
    const val SCREEN_WIDE_FILL = 1

    /** The game's own 4:3 mode, fitted to the screen between black bars at the sides. */
    const val SCREEN_4_3_FIT = 2

    /** The game's own 4:3 mode, stretched to the edges of the screen. */
    const val SCREEN_4_3_FILL = 3

    /** The number of Screen stops, for the SeekBar's max and the menu's list. */
    const val SCREEN_COUNT = 4

    /** The shape a Screen stop keeps: [WIDE] or [FOUR_THREE]. */
    fun screenShape(mode: Int): Int = (mode / 2).coerceIn(WIDE, FOUR_THREE)

    /** Whether a Screen stop stretches the picture to the edges. */
    fun screenFill(mode: Int): Boolean = mode % 2 == 1

    /** The Screen stop for a shape and a fill choice. */
    fun screenMode(shape: Int, fill: Boolean): Int =
        shape.coerceIn(WIDE, FOUR_THREE) * 2 + (if (fill) 1 else 0)

    /**
     * The switch, in the order [GameActivity] sets them: "1" for 4:3 where the
     * title offers it, else empty, which the runtime takes as unset
     * (runtime/env.h).
     */
    fun forRun(choice: Int, offered: Boolean): List<Pair<String, String>> =
        listOf(NAME to if (offered && choice == FOUR_THREE) "1" else "")

    /**
     * The shape of the surface the renderer is given when the picture fills
     * the screen: the picture's own, 16:9 or 4:3, so that Fill screen
     * stretches the picture and not black bars (GameActivity.surfaceSize).
     */
    fun surfaceAspect(choice: Int, offered: Boolean): Float =
        if (offered && choice == FOUR_THREE) 4f / 3f else 16f / 9f
}
