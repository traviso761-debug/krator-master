"""Child bodies (CHILDREN.md): the ages recorded, the stature scale, and the children's wardrobe.

Shared by tools/mpfb_build.py (in Blender: records MPFB2's age macro at each age, every item of the wardrobe refitted by
MPFB itself), tools/make_mpfb.py (a whole build: the targets become kit.morph.child, not sliders) and
tools/add_children.py (adds them to a kit and its pieces without a whole build). Plain Python: no bpy, no numpy.
"""

# the ages recorded as targets (child:<age>), in years. Below 4 a figure draws as 4; from 12 to ADULT the 12-year-old's
# target fades out while the age macro's own young end (kit target macro:age:min, MakeHuman 0.375: 19.4 years) is
# not reached yet, so the ages run on to adult with no jump
AGES = (4, 8, 12)
ADULT = 19.4
# MPFB2's children are short for their years (CHILDREN.md: boys 0.90 / 1.19 / 1.43 m against the WHO medians 1.03 /
# 1.28 / 1.49): the figure is scaled by this at each age (between the knots, linearly; 1 from ADULT)
SCALE = {4: 1.15, 8: 1.08, 12: 1.04}

# what children wear: items MPFB fits and refits itself (the library and tools/make_garments.py's), never one tools/garments
# owns (its pieces are not MPFB's mesh). A loose skirt and the kilt are here on purpose: MPFB's refit fits their hems,
# which a nearest-skin transfer misses by 8 to 12 cm (CHILDREN.md). kit.json marks each with child: true
WARDROBE = {
    'male': ['elvs_crude_t-shirt_male', 'toigo_fisherman_sweater', 'beast_m_peasant_shirt',
             'cortu_cargo_pants', 'cortu_jeans_shorts', 'toigo_harem_pants', 'beast_m_peasant_trousers',
             'voth_m_trade_kilt', 'voth_m_peasant_maxtlatl',
             'toigo_mj_cloth_shoes', 'voth_m_sandals', 'beast_m_peasant_moccasins',
             'short02', 'short04', 'short01', 'afro01', 'ponytail01', 'cortu_short_messy_hair', 'braid01', 'Low_Fade', 'mhair02'],
    'female': ['joepal_crude_t-shirt_female', 'toigo_fisherman_sweater', 'voth_f_peasant_huipil', 'beast_f_peasant_shirt',
               'cortu_cargo_pants', 'toigo_harem_pants', 'beast_f_peasant_trousers',
               'toigo_long_full_skirt', 'voth_f_peasant_cueitl', 'voth_f_trade_skirt',
               'toigo_flats', 'voth_f_sandals', 'beast_f_peasant_moccasins',
               'bob02', 'ponytail01', 'braid01', 'short03', 'chrissy_piggies_2025', 'afro01', 'elvs_double_mh_braid', 'long01',
               'Two_Braided_Cornrows_Female'],
}


def years_to_macro(y):
    """MakeHuman's age macro: 0 is 1 year, 0.1875 is 11, 0.5 is 25, 1 is 90 (piecewise linear)"""
    if y <= 11:
        return (y - 1) / 10 * 0.1875
    if y <= 25:
        return 0.1875 + (y - 11) / 14 * 0.3125
    return 0.5 + (y - 25) / 65 * 0.5


def target(age):
    return 'child:%d' % age


def is_child_target(name):
    return str(name).startswith('child:')
