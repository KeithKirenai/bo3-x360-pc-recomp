package com.mw2.recomp
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * Black Ops II's Zombies are its multiplayer's program started with launch data whose byte +860 is 1. A run
 * like that is no match to put bots in: with the bots set for the multiplayer (the launcher's Bots entry) the
 * runtime queued `map mp_raid` over the Zombies' start on the Thor, and the run never reached a level
 * (GameActivity.hasBots).
 */
class ZombiesLaunchTest {
    @Test
    fun theZombiesEntryIsAZombiesLaunch() = assertTrue(Title.isZombiesLaunch(Title.bo2ZombiesLaunchData, bo2 = true))

    @Test
    fun theMultiplayersEntryIsNot() = assertFalse(Title.isZombiesLaunch("0000000b" + "00".repeat(995), bo2 = true))

    @Test
    fun aRunWithNoLaunchDataIsNot() = assertFalse(Title.isZombiesLaunch("", bo2 = true))

    @Test
    fun otherGamesHaveNoSuchLaunch() = assertFalse(Title.isZombiesLaunch(Title.bo2ZombiesLaunchData, bo2 = false))

    @Test
    fun theLaunchDataIsOneThousandBytesWithTheModeByteSet() {
        val data = Title.bo2ZombiesLaunchData
        assertTrue(data.length == 2000)
        assertTrue(data.substring(2 * 860, 2 * 860 + 2) == "01")
    }
}
