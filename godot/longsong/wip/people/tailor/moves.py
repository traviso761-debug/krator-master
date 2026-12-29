"""the movements of Longsong's people beside the palace's: made from the project's own clips"""
import env
mf = env.mf; S, W, C, F, L, B = mf.STAND, mf.WALK, mf.CHAIR, mf.FLOOR, mf.LAP, mf.BEND
MORE = {
    'debate': ('monk_debate_clap', 20, S), 'listen': ('monk_debate_listen_seated', 10, L), 'radio': ('ops_radio_tune', 12, S), 'cipher': ('ops_cipher_write', 12, S), 'point': ('ops_map_point', 12, S),
    'tinker': ('artisan_clockwork_tinker', 12, S), 'lens': ('grind_lens_rotary', 15, S), 'pour': ('pour_high_chai', 12, S), 'bellows': ('forge_pump_bellows', 15, S), 'hammer': ('hammer_anvil', 20, S),
    'saw': ('saw', 15, S), 'dig': ('dig', 15, B), 'unload': ('caravan_unload_crate', 15, B), 'kata': ('warden_staff_kata', 20, S), 'spar': ('warden_spar_pair', 20, S), 'watch': ('pilgrim_applaud_watch', 12, S),
    'bucket': ('walk_bucket', 20, W), 'bench': ('craft_bench', 12, S), 'chop': ('ual_chop', 15, B), 'heian': ('heian_shodan', 20, S), 'guard': ('unarmed_guard', 12, S), 'block': ('guard_block_1', 20, S), 'kick': ('kick_front', 20, S),
    'carry': ('walk_carry', 20, W), 'lie': ('lie_bed', 10, None), 'lean': ('lean_rail', 10, S), 'laugh': ('laugh_stand', 12, S), 'argue': ('argue', 12, S), 'shrug': ('shrug', 12, S, 'once'), 'nodding': ('nod', 12, S, 'once'),
}
mf.MOVES.update({k: v for k, v in MORE.items() if k not in mf.MOVES})

# a monk who stands, stands still: the crowd's clip of standing turns its hips by ninety degrees in two seconds
for _k in ('stand', 'wait', 'behind', 'bear'):
    _m = mf.MOVES[_k]; mf.MOVES[_k] = ('idle_12',) + tuple(_m[1:])
