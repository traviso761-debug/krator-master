import os, sys, json, urllib.request

sys.stdout.reconfigure(encoding='utf-8')

batch_dir = r"C:\Users\travi\Documents\krator-audio\intake\2026-10-30-space-arps-discord"
audio_dir = os.path.join(batch_dir, "audio")
previews_dir = r"C:\Users\travi\Documents\krator-audio\lab\previews"
os.makedirs(audio_dir, exist_ok=True)
os.makedirs(previews_dir, exist_ok=True)

downloads = [
  # 1. Spacey Ambience Tracks
  {
    "id": "lotsofsounds-space-station-ambience-174450",
    "fs_id": "fs-174450",
    "title": "Space Station Subsurface Ambience",
    "url": "https://files.lotsofsounds.com/sounds/174450.mp3?Expires=1793363460&Key-Pair-Id=K3OS3T9I931VRM&Signature=l9mYBemk96RUZ1p3PEoU-rbjC1~uw~~LhthawbFS4XHOv5vUSIy1odsONws220GBhk~jnDNcpBjkc6h-ySXBisml1vivgprb9dIOdD6wn0O5GHwjey9tmyMF7WBTg5VRJg23zFs4jlJFt82E7ynvQTutY1GbxJDWUGKKfWmyC~dYrEhxibKCKT3y7ghmWEwiZxFDo01TbnOciNiYefXEiTraWVpEz~OZIZywGJvDOIHmP40psfDuLljL7DpbeTz7h4-mnOZhFDfmaruH4tTv1m8dvUuklH55u-gC2MoUVnqfGoIkaLX8spHPSpqjNANjJLJ-mFkc5ugUIaxVbpxQNQ__",
    "duration": 151.42,
    "category": "amb.bed",
    "tags": ["space", "ambience", "station", "sci-fi", "drone", "cosmic", "deep-space"],
    "notes": "Deep droning sci-fi space ambience with bass-boosted resonance for space stations and cosmic voids."
  },
  {
    "id": "lotsofsounds-space-atmosphere-remastered-660108",
    "fs_id": "fs-660108",
    "title": "Space Atmosphere Remastered Bed",
    "url": "https://files.lotsofsounds.com/sounds/660108.mp3?Expires=1793363467&Key-Pair-Id=K3OS3T9I931VRM&Signature=r9TanIikQ7psn11~tJkz-Q-SpVNf9fIV7y-lAMfPoudCYr2XOM9f6OLDffsqGWXfxezUbTbqgFuTz3G0GfnizTNbbDp6RpIWNIb6~3iyOyeKPxU3dlQmpfo6J0fWFr2ZM6Fb4bCcFPqGfAlGgoVkHesxQUTmV4Qn7eS8~H8CJv9lVvJdJdO1EABm6jKDS7Gok0ZiVb2L1NO71~NzCOvdtAkcTMYFSAIKfK4r~7s17j1F1t95Yi8x4WhdIc6-Cncr1ZBc8M~udAQDQ5pYZ9Ff5AkT2Zy0SvvCkFBevw8x0QBXpAjeZmQlza-y9e9M~ZLeFRIhimxqq2TYZG9JNwwjzQ__",
    "duration": 99.04,
    "category": "amb.bed",
    "tags": ["space", "atmosphere", "bed", "cosmic", "sci-fi", "ethereal", "airless"],
    "notes": "Expansive, wide-stereo remastered cosmic atmosphere bed for outer wall and airless environments."
  },
  {
    "id": "lotsofsounds-archi-soundscape-space-38969",
    "fs_id": "fs-38969",
    "title": "Archi Space Drone Soundscape",
    "url": "https://files.lotsofsounds.com/sounds/38969.mp3?Expires=1793363497&Key-Pair-Id=K3OS3T9I931VRM&Signature=GP0ScFsYU46STHLs7KlbhqhifU4L9uAtZ~8DQzAWxHo-s6l2vwESE29RQgmFY0of~GRx4UhtNTXMnXTlBW6uxJhsM3MAz-yfkQDKwKfO3kvPbi5LbDkbBliMvSO0uzArjFM-oVWTciJylQ8LKGGpaH0XqzSxkkMTDBYo0ut8AcXmNy438p6T~1R7be9IpE9XVI8IdJEMdloPjJ6RRxsCA1sigyzImT-hVkxlvUz4ydUx-8BxawvPZwvvuldkj4iWVd1gCVaMjd4HDnjERiy7dGn-vEEaWZ51Yjn0dF38~p2aqpRncSdx5OWOSoc04-rCvjdm-Q-y1Wrj4cmue7Socw__",
    "duration": 70.0,
    "category": "amb.bed",
    "tags": ["space", "drone", "soundscape", "sci-fi", "ambient", "outer-space"],
    "notes": "Eerie architectonic space soundscape with low sub-octave rumble and mystic cosmic drift."
  },
  {
    "id": "lotsofsounds-spacedrone-ambient-20703",
    "fs_id": "fs-20703",
    "title": "Cosmic Spacedrone Horizon",
    "url": "https://files.lotsofsounds.com/sounds/20703.mp3?Expires=1793363504&Key-Pair-Id=K3OS3T9I931VRM&Signature=X3oJX96KTPauvAop8vfo-zopyculWIyTykJrm~q1NXB7gAFBKXZ4ifV~dNT6qlpBjSUuXKH1J28w2GlD6~Kl6KkOk4z8FHR02aTAjgeg09s3maBcK8AlB~9t9ACpGlxCqpmw~mLyIgJ-dZ7MvzH79mV1HWFElB6BkGJtJQMZExESE2n0Zp~ar0UcmXDRvWdPFS7-utDTrJ2RAEz6ORvcPxirf~N6Jp-SbqfBBiw9EoHxYzMvw62MBIqCjGaQAiDgF15HPR814uF1e7Q2Xz4E-iZ8dFyxXCX2JikkSM7DPFlaBcABtkgAcQUFzzKDYK2eJafQ2msUmReFMHunTaGgpQ__",
    "duration": 61.92,
    "category": "amb.bed",
    "tags": ["space", "drone", "horizon", "ambient", "synthesized", "atmospheric"],
    "notes": "Smooth synthesized deep-space horizon drone with warm analog harmonics."
  },
  {
    "id": "lotsofsounds-deep-space-ambiance-322325",
    "fs_id": "fs-322325",
    "title": "Deep Space Infinite Ambiance",
    "url": "https://files.lotsofsounds.com/sounds/322325.mp3?Expires=1793363511&Key-Pair-Id=K3OS3T9I931VRM&Signature=nfJgJDSPrzPr8-W68HnPNlq1N0nvCU3nz-9TTV-TzOkj9-Pvwu9MJ2vGU3onmGZyqCNq0G4XT75hm7N3tFabyyr-DXj8U8j~w59hsylXjLoUQpTmy9zU1GiriO4sKrDKJqRfvSiCAl~lIoOJhRcTNjcLDbkACUyGtErK~AeTz2sQjCwi3DNmLbS7USJ9b0xMGNUDylGej8Da~Hho~n7JeHsVG5aOQtdbg0m3V2UA0mbC6P2HyzUmXGhC5yYuyWUfURZ5S~6rWNwwZC6o4b46~0UC31S3HlKFr20CNp0tpzRGrued3hKIWSVI8voGfU6dxkAKaxuIzPp-WV7slA6n7g__",
    "duration": 157.01,
    "category": "amb.bed",
    "tags": ["deep-space", "ambiance", "infinite", "void", "cosmic", "meditative"],
    "notes": "Over 2.5 minutes of uninterrupted deep cosmic void atmosphere with slow shifting spectral filter sweeps."
  },

  # 2. Arpeggios
  {
    "id": "lotsofsounds-space-arp-f-chord-473996",
    "fs_id": "fs-473996",
    "title": "Cosmic Space Arp (F Chord Atmosphere)",
    "url": "https://files.lotsofsounds.com/sounds/473996.mp3?Expires=1793363433&Key-Pair-Id=K3OS3T9I931VRM&Signature=nsfnqqQrFoUiRqcKikuJ8eLDnUnNkWAG4n6yhoT28UZ5h1E9DVs5y3KTJgAfMnk0gy6kWtoVvw0S008h8CmOjoTe8bP1rGUPy3g5WSMMMCyyvY2p~~JKtOh1-QbzrYHiCJ~0xe9UnT~uSAYzsLbQnfrwuBRclay6JwlImj1fvvpFYsysuqnoHc6HSE2hKkD6EjXKtXwwExVkUewo9hfxaYpCMiJmgcF1VhfDw5aZ8G0kwOY4BUunvB8jI573U6A-C-aKyCyLoSZT7aOYhDfyAdKLB6Tq0ojCt9Y2RNI~3IEPe~WFBMVgkJo-ugRa0bGCmgZ~7z1jiP2kj~fOZvSsrg__",
    "duration": 150.83,
    "category": "mus.lead",
    "tags": ["arpeggio", "space", "arp", "synth", "f-chord", "melodic", "lead"],
    "notes": "A hypnotic 2.5-minute spacey arpeggiated synth line in F, creating an ethereal cosmic atmosphere."
  },
  {
    "id": "lotsofsounds-arpeggiated-bass-loop-509466",
    "fs_id": "fs-509466",
    "title": "Arpeggiated Bass Synth Loop (120 BPM)",
    "url": "https://files.lotsofsounds.com/sounds/509466.mp3?Expires=1793363519&Key-Pair-Id=K3OS3T9I931VRM&Signature=lbpL~Itho1E1BkCUlOrmxZ8Kgu0REZrcYRZE2xtOq4Ie0W4Qx5yBvc3VJoSfdTsybOCqCcuyRxrrOC89FulTRtwneuNIfCqM--4rmf7xQye4cQeADjcKpym0vOmzTdiwiE2IKwNsa9YM8EMdLZAtGJJrTj1nD54LKIVHJWoaCwcdqA2lfwoJR7lXvTJvqxMe4HkGA7Mtc~Oggl2yfmRZhr~XSjFR6u4eaDmnOedbITkdnooDKF9ZxdPMgzHH5tr0j0zdAfBD0iO~THx-3BppwNJ7FWwakZAiLjaqmNefWa6l8UVSRlnzLpSkgIICG4sDaOEqcQuUBqWY03ea0-vwfg__",
    "duration": 22.0,
    "category": "mus.loop",
    "tags": ["arpeggio", "bass", "loop", "120-bpm", "synth", "rhythm", "electronic"],
    "notes": "Driving 120 BPM arpeggiated electronic bass riff with cycling chord progression."
  },
  {
    "id": "lotsofsounds-synth-pluck-arp-261208",
    "fs_id": "fs-261208",
    "title": "Hypnotic Synth Pluck Arp Loop",
    "url": "https://files.lotsofsounds.com/sounds/261208.mp3?Expires=1793363525&Key-Pair-Id=K3OS3T9I931VRM&Signature=aCmQwOQH67qaGb76zhHF2eOUz8JpMTK8oweagdJ5vzcMIxX2qCm7mzZbUgkI-lQ2a3UQc7Rcs82hvPy5UZHzs3~EwYIA~~Kr4123OOPoJchRvHnB839T7TfGCrI2Xyjqh265LFKvtT5G2Je8RR~0C-HD2X~~g9pObFNijCIKar6zE~4f5G5LHW2WHK50sDwBWt1tmKNzhPaPbY4p8hmM9ZA4k3fKMZaN6RD28qkbpMTKnRwqW6fm6m4PFPquF01vjLE6hF75rThzIqmr7iy~BX2pDXiJe4a~nQEmUqh23i0jGeBrt46nEdpCo8bZHxgtfZ-YRo9xKc8LDFIxNGzAIA__",
    "duration": 9.26,
    "category": "mus.lead",
    "tags": ["arpeggio", "pluck", "synth", "loop", "motif", "melodic"],
    "notes": "Delicate high-frequency synthesizer pluck arpeggio sequence with subtle rhythmic groove."
  },
  {
    "id": "lotsofsounds-ambient-bg-arp-loop-651797",
    "fs_id": "fs-651797",
    "title": "Ambient Pulsing Arpeggio Loop",
    "url": "https://files.lotsofsounds.com/sounds/651797.mp3?Expires=1793363532&Key-Pair-Id=K3OS3T9I931VRM&Signature=MZdhA4IjB4S9mdnxLYb3E1OAkBNlfpmrbvdTy7X-vYaoSLf-dB8purvxSZd9BCHc7~y1Eb7R-Q76SCOcA7kdUXXM3y7JMJ5wDdM9MQ94QUXjbjXeRGWLk8IJzAaD-lzpUIQuQ1JQQ0T7YSErbCSHGAkdD9dcWiRrcDTSud~9Ea60SwlClT-JDFBLMNhsZyzrXtn8HJ4ydesu~NIIUG0U8b5yF2Wcsv61rSMHXpcaFl172EhIRKs0Zzx~-vVikuXfWtenxUgCG97itK4C41yulvsD9IMgKjzUIeRb6WmUNlH-tyVEyn-SF6S1dXfGoDJrqCsECQkJy2puiYK4vso7-g__",
    "duration": 8.0,
    "category": "mus.loop",
    "tags": ["arpeggio", "ambient", "loop", "synth", "pulse", "seamless"],
    "notes": "Soft, seamless ambient synthesizer arpeggio loop designed for rhythmic background layer."
  },

  # 3. Discordant & Dissonant Noises
  {
    "id": "lotsofsounds-discordant-space-drone-262357",
    "fs_id": "fs-262357",
    "title": "Discordant Retro Space Drone",
    "url": "https://files.lotsofsounds.com/sounds/262357.mp3?Expires=1793363575&Key-Pair-Id=K3OS3T9I931VRM&Signature=fGWb5bbv0s56K8XcLiGfcdd3LGMdkPdqFipvspehtx2BalbUoIh02VbIk6pzNWrjxv7wBD9CnmKo6iltdQd86COm-kJhRDHK3OM75Hh~vby78kSl--eOV3~Y2qmXS~q0ir5GkQ3VLZuuEb5tbQGRsKVkvk5SIAqD0RWwcxhTamS6zPUE215oXUxynsqhidSVnAPzTqRZKB6da7ZiyP5SsKPXBjpLnJz-ouFOc0jXjnzec0-HfsDrDfPxacAuAT3k5L0AKXa5se76swYvvW6FfuriRyw4p5FEukSImPW0HDcyYVvTvZBW0pyL3CEmHPNxgbmKJakWdg4snV6-TNN0jA__",
    "duration": 272.64,
    "category": "amb.bed",
    "tags": ["discordant", "dissonant", "space", "drone", "noise", "retro-scifi", "void"],
    "notes": "Massive 4.5-minute reverberant discordant noise drone with vintage sci-fi harmonics and unstable resonance."
  },
  {
    "id": "lotsofsounds-bowed-metal-dissonant-drone-197302",
    "fs_id": "fs-197302",
    "title": "Bowed Metal Dissonant Resonance Drone",
    "url": "https://files.lotsofsounds.com/sounds/197302.mp3?Expires=1793363581&Key-Pair-Id=K3OS3T9I931VRM&Signature=tuITpVIcggKig5gTF3Vndr9bwKHPmgkhUBDZOdHPY7f7CiQkvwMmHxt~RzByJLt~NZXHcGRS5UIBuye-DZKRperJNexKQpTTYTnsUdczeo2~PQ-zQtF7l5DHYnLCBvB4HRhwmjWPgm5ZBnKxzaBeBkyEn2GY4AkNgiJIFqzPmXXEhOcoNV74em4ZkRAfgtcJiZdPzypWXnw41GqlNkqpSEwF2Mx7uvG-0GsnihWJnmcJFCo7CJgplK2MBWUFJuEPdYMhATL-F9SUeeahKYygU7-V-iPqwRwX7-PhyGxP5w-u9DwlOk2yiJjNhH~HDcCdktNhiPfnugfa5QMtP5MtDA__",
    "duration": 41.38,
    "category": "sfx.env",
    "tags": ["discordant", "dissonant", "bowed-metal", "friction", "creepy", "industrial", "horror"],
    "notes": "Dissonant metallic drone produced by bowing architectural steel; eerie microtonal squeals and friction hum."
  },
  {
    "id": "lotsofsounds-shimmering-dissonant-pad-702184",
    "fs_id": "fs-702184",
    "title": "Shimmering Dissonant Filter Pad",
    "url": "https://files.lotsofsounds.com/sounds/702184.mp3?Expires=1793363587&Key-Pair-Id=K3OS3T9I931VRM&Signature=puOUld20Gw4t-VIkP~nEb1Q90wQpTPihBmfzBv7cgoxXJokZXRnjv1HV4BYeYPnZIb~InMWxpspkwZfZqRCvRSEZDJ9ugLvvED7MagHPFFngvbTSk7Gdj~tdHr5EN7aDBaaTRQaP0~kRx8TF66n5KMrTDwxP15e5zFOTqGzTXIwIYZCQluW5WfkSfjv3~Lz~m9SACJBct57wYW7eZZlA1tXfHB~pz2Nv2j6cgG2TZdUEgv9EEdVzHL02etyWNswBHJrNkfNl~g0juNQ3YPPbickJl9uUKbBQJRtGC86OZk8yOvpJOZQ6MElLSKKMzYIl~fdktLNz7OOwv9g5vE1d5Q__",
    "duration": 35.31,
    "category": "mus.sting",
    "tags": ["discordant", "dissonant", "pad", "filter-bank", "synth", "shimmer", "alien"],
    "notes": "Smooth, dissonant synthesizer pad with complex flowing filter-bank modulation and subtle harmonic dissonance."
  },
  {
    "id": "lotsofsounds-piano-dissonant-horror-52301",
    "fs_id": "fs-52301",
    "title": "Dissonant Horror Piano Swell",
    "url": "https://files.lotsofsounds.com/sounds/52301.mp3?Expires=1793363594&Key-Pair-Id=K3OS3T9I931VRM&Signature=KIYPupB833mlAZKML5FBWWY083DPTZSL~VCKXrzT0RVghN8v1mN3NelRtdcGfNgZOcHFyh9-AFNrAR6tIRgt1CdGnSNK9AsFPNkbspEmtMWzEiO05bJp4U8zc0oFRaj9pTKzZLcZnB4IR2xBu317rco-nK3ClP2PpoyB094gTBvfItpiprIKbiSL4o33VrCLOfznQaSilzt9IYM9kmRpHYKLSO~VWwizHB2quNOPtrY0m81A0I~1zr7Se07C2DjivZoiKbBO3ZOawUW3NzAuSE5CrhmhMtBdbs8M2uBMqOpeyprnfkXqa-jc9nq5fRPOiAgknPa32A0Gu92dg56wtQ__",
    "duration": 38.99,
    "category": "mus.sting",
    "tags": ["discordant", "dissonant", "piano", "horror", "cluster", "acoustic", "stinger"],
    "notes": "Acoustic keyboard cluster chords and dissonant overtones producing psychological tension."
  },
  {
    "id": "lotsofsounds-drone-alien-ambiance-169013",
    "fs_id": "fs-169013",
    "title": "Alien Extraterrestrial Drone Texture",
    "url": "https://files.lotsofsounds.com/sounds/169013.mp3?Expires=1793363623&Key-Pair-Id=K3OS3T9I931VRM&Signature=CX-4ZM0VRpvsWTezJYgK~ajX1mnghZVODkyxvxC~h8QDyhZ2mC9J6aHIjaiFwDDRikMrt5yTD-TEhBa6WjlL~vA-8aZeIsmiSQXopzU0xegX1YIK12bSGZEUQwFlL~Yo8bOBHLisqlGtszZ7UZ6Ua0izrDIEXnT66d9-5hKbViSRniLyFvmOPZonwvaIfIf7cGi7a5e1AXKkYevFAIJW33I8oeoY46q90HzzFD2uUPWBhBgUxbiw6Nsq~jb7r76ak1bmULXvZ5Iwy6EOA23wUHQdCUzSV--IWX69-JK8ER1Caek5F7B58MRy5BnAw0BvF2-MwOiDpeZHEMXp43Rirw__",
    "duration": 52.0,
    "category": "sfx.env",
    "tags": ["discordant", "alien", "drone", "texture", "extraterrestrial", "otherworldly"],
    "notes": "Discordant alien organic texture with high-pitched fluctuating overtones and low rumble."
  },
  {
    "id": "lotsofsounds-eerie-nightmare-sequence-368719",
    "fs_id": "fs-368719",
    "title": "Eerie Nightmare Dissonant Sequence",
    "url": "https://files.lotsofsounds.com/sounds/368719.mp3?Expires=1793363629&Key-Pair-Id=K3OS3T9I931VRM&Signature=PqaBRD2bFyzuHN0YzUfw9exH1rYsmcV7VomR72-x7woQ~Demm9e8skFr2jDzzXD3QEprI6ysXx49yfSvRP3ebovOuft13XWG02yfvVhvtz-pTMw3FIVJZt-6FwSiJW6GLNug2XHIuUjp6dX8I25tlLmoxc47~-f6ckne2L3sXakR0lUGz4vQtR7MjYD7gpY8nxMlSmf3NZsV9mfxFk1ogEvfOV7G4nRTr8sgenKCwHtnc5Cung~li6wRjnPtsA5tMkNQmJG~Eoh4Sdh9ymd5C81lHo~VJt92WYt1~ObyixN8r~pQiBhV~18-3l4qvnr88HlMDCXosB-y0IvMOisAlg__",
    "duration": 95.29,
    "category": "mus.sting",
    "tags": ["discordant", "dissonant", "electronic", "dread", "nightmare", "suspense"],
    "notes": "Haunting discordant electronic sequence evoking dread and otherworldly peril."
  }
]

print(f"Starting download and ingestion of {len(downloads)} audio clips...")

# 1. Download files
downloaded_clips = []
for item in downloads:
    cid = item['id']
    fname = f"{cid}.mp3"
    target_path = os.path.join(audio_dir, fname)
    preview_path = os.path.join(previews_dir, fname)

    print(f"Downloading {cid} -> {fname}...")
    try:
        urllib.request.urlretrieve(item['url'], target_path)
        # copy to previews directly
        with open(target_path, 'rb') as f_src, open(preview_path, 'wb') as f_dst:
            f_dst.write(f_src.read())
        print(f"  ✓ Saved ({os.path.getsize(target_path)} bytes)")
    except Exception as e:
        print(f"  ✗ Download error for {cid}:", e)
        continue

    entry = {
        "id": cid,
        "title": item["title"],
        "creator": "Lots of Sounds (" + item["fs_id"] + ")",
        "source": "https://freesound.org/s/" + item["fs_id"].replace("fs-", "") + "/",
        "license": "cc0",
        "licenseText": "Creative Commons Zero 1.0 Universal (CC0)",
        "category": item["category"],
        "tags": item["tags"],
        "notes": item["notes"],
        "duration": item["duration"],
        "file": f"intake/2026-10-30-space-arps-discord/audio/{fname}",
        "share": True,
        "status": "approved",
        "attribution": f"\"{item['title']}\" via Lots of Sounds / Freesound #{item['fs_id'].replace('fs-', '')}, dedicated to the Public Domain under CC0 1.0 Universal.",
        "origFile": fname
    }
    downloaded_clips.append(entry)

# 2. Write batch clips.json
batch_manifest = {
    "batch": "2026-10-30-space-arps-discord",
    "date": "2026-10-30",
    "description": "Curated spacey ambience, melodic/bass arpeggios, and discordant noises from Lots of Sounds CC0 catalog",
    "count": len(downloaded_clips),
    "clips": downloaded_clips
}
with open(os.path.join(batch_dir, "clips.json"), "w", encoding="utf-8") as f:
    json.dump(batch_manifest, f, indent=2)

# 3. Append to master clips.json
master_clips_path = r"C:\Users\travi\Documents\krator-master\core\audio\data\clips.json"
with open(master_clips_path, "r", encoding="utf-8") as f:
    cat = json.load(f)

existing_ids = {c["id"] for c in cat["clips"]}
added_count = 0
for dc in downloaded_clips:
    if dc["id"] not in existing_ids:
        cat["clips"].append(dc)
        existing_ids.add(dc["id"])
        added_count += 1

with open(master_clips_path, "w", encoding="utf-8") as f:
    json.dump(cat, f, indent=2)

print(f"\nSuccessfully added {added_count} new clips to master catalog! Total clips: {len(cat['clips'])}")
