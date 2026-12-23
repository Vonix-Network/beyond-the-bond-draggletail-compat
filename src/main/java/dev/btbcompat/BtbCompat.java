package dev.btbcompat;

import net.neoforged.fml.common.Mod;

/**
 * Marker mod entry point. The actual fix is the shadowed
 * {@code beyondthebond.mixins.json} resource at the jar root, which sets
 * {@code injectors.defaultRequire} to 0 so the known @Redirect conflict between
 * Beyond the Bond and Draggle-Tail Utils is skipped instead of being fatal.
 */
@Mod("btb_dtucompatzeo")
public class BtbCompat {
    public BtbCompat() {
    }
}
