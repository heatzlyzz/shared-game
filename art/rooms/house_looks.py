"""Colours, materials and furniture of the seven houses (see house_kit.Room.furnish for the short words)."""


def look(paper, floor, trim, curtain, *rugs, **more):
    """A paper starting with "=" is a tile or another material by its own name."""
    made = {"floor": floor, "trim": trim, "curtain": curtain, "rug": [tuple(r.split()) for r in rugs] or [("1f2b45", "78211f", "b85c33")]}
    made.update({"wall": paper[1:]} if paper.startswith("=") else {"paper": paper})
    made.update(more)
    return made


# base, motif, gold; pattern: 0 flowers, 1 stripes, 2 stars, 3 diamonds, 4 waves, 5 snowflakes
PAPERS = {
    "plum": ("6b3558", "854a70", "d8a860", 3), "blush": ("d9929a", "e6a9ad", "f0cf98", 1), "mint": ("6fae98", "86c2ab", "e8d79a", 0), "skyblue": ("8fbcd0", "a6cedd", "f0e2b8", 1), "lilac": ("8d79b5", "a08cc6", "e8cf8f", 2), "peach": ("dfa57c", "ecb891", "f6dca6", 0), "teal": ("2f6e74", "3d858a", "d9b46a", 3),
    "moss": ("4d6b3c", "5f8049", "c9a94f", 0), "forest": ("28493a", "355c49", "b99544", 3), "wheat": ("cfae6b", "dcc083", "9b7a3a", 1), "goose": ("7e9c86", "93b09a", "e9dcae", 0), "claret": ("6f2530", "85343f", "caa050", 3), "pond": ("5f9aa0", "76aeb2", "e4d6a4", 4),
    "sea": ("3a7391", "4c88a5", "d9ecea", 4), "foam": ("bcd8d6", "cfe5e2", "7fb1b4", 4), "buoy": ("e2dac6", "c9584a", "b4473b", 1), "deep": ("23425c", "315673", "8fb7c4", 4), "sand": ("d8c096", "e4d0ab", "b08c55", 4),
    "royal": ("4a2f7a", "5d3f92", "d9b04e", 3), "gold": ("c79a45", "d6ad5c", "7a4f22", 0), "ruby": ("8a2338", "a0334a", "dcb258", 0), "pearl": ("d9cdc6", "e6dcd6", "c9a45e", 0), "emerald": ("1f6a54", "2c7f67", "dcb458", 3), "rosegold": ("c98a86", "d79f99", "f0d2a0", 3),
    "circus": ("efd9a6", "d9604a", "b8432f", 1), "toybox": ("3f8f8c", "52a5a0", "f2c95c", 3), "sprout": ("9dbb62", "b0cb78", "f1e6b2", 2), "clockwork": ("a9683f", "bb7a4e", "e6bd6a", 3), "cream": ("ead9b0", "f3e6c4", "d08a4a", 2),
    "frost": ("9cc7dc", "b4d8e8", "f4fbff", 5), "ice": ("6fa3c8", "87b6d6", "e6f5fc", 5), "berry": ("8f4468", "a5587c", "f0d4e2", 5), "aurora": ("2f6f78", "3f8a8a", "a8ecc0", 5), "cocoa": ("7a5240", "8c6250", "e4c9a4", 5),
    "midnight": ("1f2a56", "2c3a6e", "e2c878", 2), "nebula": ("533a78", "684c90", "e6a8c8", 2), "comet": ("2f5a86", "3f6f9e", "f0dca0", 2), "brass": ("a98544", "ba975a", "5a3f22", 3), "dusk": ("8a5f86", "9e739a", "f2cf9c", 2),
}
# floors made of planks: tint. Tiles: two colours, size, chessboard or not, shifted rows
PLANKS = {"honey": (.86, .58, .32), "cherry": (.56, .24, .15), "ash": (.78, .72, .62), "deck": (.48, .62, .66), "walnut": (.36, .22, .15), "snow": (.82, .88, .92), "violet": (.42, .32, .5)}
TILES = {"marble": ("f0ebe2", "2b2a33", .6, 1, 0), "rose": ("f1dcd2", "b9606a", .33, 1, 0), "lake": ("dfe9e4", "3f7f8c", .25, 1, 0), "lemon": ("f3ead0", "e0b13e", .33, 1, 0), "moss": ("e6e2cc", "5a7d4f", .33, 1, 0), "royal": ("efe6da", "6a4a9a", .45, 1, 0), "toy": ("f0dfb4", "d2563f", .4, 1, 0),
         "icefloor": ("cfe6f0", "9fcbe0", .5, 1, 0), "star": ("26305c", "3d4a86", .5, 1, 0), "slate": ("5b636c", "6d767f", .45, 1, 0),
         "plates": ("8fae86", "9bb891", (1.7, 1.02), 0, .5), "rustplates": ("c08a62", "b57e58", (1.7, 1.02), 0, .5), "blueplates": ("7fa0b0", "8babba", (1.7, 1.02), 0, .5), "grating": ("565d5f", "646c6e", .3, 1, 0),
         "iceblocks": ("d6ecf5", "c2e0ee", (.8, .42), 0, .5), "subway": ("f0ebdd", "f0ebdd", (.24, .12), 0, .5), "pinkwall": ("e8a9ae", "e8a9ae", (.2, .1), 0, .5), "bluewall": ("5f9fb8", "5f9fb8", (.2, .1), 0, .5), "goldwall": ("e2bd62", "e2bd62", (.2, .1), 0, .5), "pine": ("d8a669", "c8935a", (2.4, .14), 0, .37), "nightwall": ("3a4a8c", "3a4a8c", (.2, .1), 0, .5)}
WARM, ROSY, COOL = "Color(1, 0.72, 0.42, 1)", "Color(1, 0.68, 0.5, 1)", "Color(0.86, 0.92, 1, 1)"
BATH = dict(lower=2, valance=False)

LOOKS = {
    "townhouse": {
        "living": look("blush", "planks_honey", "f4e6d8", "8a3f63", "5a2f52 b5566e f0cf98", "3f5f7a e6c9a4 c9566a"),
        "hall": look("plum", "planks_cherry", "eadbd0", "c98a4a", "3a1f3a b04a62 e8c07a", tint=ROSY),
        "study": look("teal", "planks_walnut", "d8c4a0", "b5653a", "1f3f48 c99a5a 7a2f3a"),
        "kitchen": look("skyblue", "tiles_rose", "f6efe2", "d86a6a", "b9606a f1dcd2 6fae98"),
        "dining": look("plum", "planks_cherry", "eadbd0", "d9a05a", "4a2440 c97a72 f0d49a", tint=ROSY),
        "bedroom": look("lilac", "planks_ash", "f0e8f0", "5f4a94", "4a3a78 9a86c8 f0d49a", tint=ROSY),
        "bathroom": look("mint", "tiles_rose", "f6efe6", "f0c8c4", "b9606a f4e4dc 6fae98", tiles="tiles_pinkwall", **BATH),
        "sewing": look("peach", "planks_honey", "f4e8d8", "3f8a86", "2f6a6a e8b07a c9566a", "8a3f63 f0d8c0 3f8a86"),
        "guest": look("mint", "planks_ash", "f2ecdc", "c9705a", "2f5f56 a9cbb4 e8b86a"),
    },
    "manor": {
        "living": look("moss", "planks_walnut", "d9c79a", "9a4a2f", "2c3a1f 8a3a2a d9b050", "2c3a1f c8b080 8a5a2a", beams=True),
        "hall": look("claret", "tiles_marble", "d9c49a", "2f4f3a", "4a1822 2f5240 d9b050", "4a1822 2f5240 d9b050", ceiling="c0ad88"),
        "study": look("forest", "planks_cherry", "8a6238", "7a2f2f", "1c2f26 7a2a2a c9a050", "3a2a1a a08050 5a2a1f", ceiling="a8926a", beams=True),
        "kitchen": look("wheat", "tiles_moss", "eadfbe", "4f7a4a", "3f5f38 e2d4a4 b5653a"),
        "garden": look("goose", "tiles_moss", "f0ead4", "6f9a5a", "3f6a4a d8e0b8 e0a04a", lower=0, valance=False, fill=.9),
        "bathroom": look("pond", "tiles_moss", "eee6cc", "e0d8b8", "3f6a5a e2dcc0 d9a050", tiles="tiles_subway", **BATH),
        "bedroom": look("goose", "planks_honey", "ece2c4", "3f6f50", "2f4f3c 8fb08a e2c070"),
        "dining": look("claret", "planks_walnut", "d9c49a", "2f4f3a", "2f4f3a 8a3a3a d9b050", beams=True),
        "eggs": look("wheat", "planks_ash", "f0e6c4", "4f7a4a", "3f6a4a f0dfb8 e0a04a", "8a5a2a e8d8a8 3f6a4a"),
        "music": look("pond", "planks_cherry", "eee2c0", "9a4a2f", "2f4f4a 9ab8a8 d9a050"),
    },
    "lighthouse": {
        "living": look("sea", "planks_deck", "f2ede0", "d0503f", "23425c d0503f f2ede0", "23425c c8dcdc d0503f"),
        "hall": look("buoy", "planks_deck", "f4efe2", "2f5f7f", "2f4f6a c8dcdc c9584a", lower=1),
        "kitchen": look("foam", "tiles_lake", "f6f2e6", "3f86a0", "2f6a80 e4efe8 e0a04a"),
        "study": look("deep", "planks_walnut", "b98f5a", "c9803f", "1c3448 4f8a9a e0b060", beams=True),
        "bathroom": look("foam", "tiles_lake", "f6f2e6", "e8f0ee", "2f6a80 e4efe8 d0503f", tiles="tiles_bluewall", **BATH),
        "boat": look("sand", "planks_ash", "e8dcc0", "3f7a94", "2f5f7a d8c8a0 d0503f", beams=True, lower=0),
        "bedroom": look("deep", "planks_deck", "e2dccb", "d0703f", "1c3448 3f7a94 e8b86a"),
        "lamp": look("buoy", "planks_walnut", "f2ede0", "2f5f7f", "2f4f6a d0503f f0e0b0", tint=WARM),
    },
    "mansion": {
        "living": look("ruby", "planks_cherry", "e8cf9a", "c9973f", "4a1424 2f2a5a e0b458", "4a1424 d8b870 7a2438"),
        "hall": look("gold", "tiles_marble", "f2e6cc", "6a2f7a", "4a1f5a 8a2a4a e8c060", "4a1f5a 8a2a4a e8c060", ceiling="e6dac0"),
        "kitchen": look("pearl", "tiles_royal", "f4ece0", "7a4a9a", "5a3f86 e8dcd0 d0a04a"),
        "study": look("emerald", "planks_walnut", "b98a4a", "8a2f3f", "163f34 8a2a38 dcb458", ceiling="b8a47c", beams=True),
        "dining": look("royal", "planks_cherry", "ecd8a4", "b8862f", "2f1c52 9a3a5a e6bf60"),
        "bedroom": look("royal", "planks_violet", "eedcb0", "c99a3f", "2f1c52 7a5ab0 e6bf60", "2f1c52 c8a8d8 e6bf60", tint=ROSY),
        "guest": look("emerald", "planks_honey", "eedfb8", "c98a3f", "1c4a3c 5fa088 ecd08a"),
        "bathroom": look("rosegold", "tiles_marble", "f4e4d4", "f0dcc0", "8a4a4a f0dcc8 dcb050", tiles="tiles_goldwall", **BATH),
        "ball": look("pearl", "planks_honey", "f0dfae", "8a2338", "5a1a2c b03a4e ecc870", ceiling="e8dcc4", fill=.8),
    },
    "toyworks": {
        "living": look("sprout", "planks_honey", "f4ead0", "d2563f", "2f5f4a e0b13e d2563f", "d2563f f2e0b0 3f8f8c"),
        "hall": look("circus", "tiles_toy", "d2563f", "3f8f8c", "2f6f6c e8b83f d2563f"),
        "kitchen": look("cream", "tiles_lemon", "f2e4c0", "d2563f", "3f8f8c f2e4c0 e0b13e"),
        "work": look("clockwork", "planks_ash", "d8b27a", "3f7f7c", "3a2a1f a86a3f e8b83f", beams=True, lower=0, fill=.75),
        "study": look("toybox", "planks_walnut", "f0deb0", "e0a03a", "1f4f50 e0b13e d2563f"),
        "bathroom": look("cream", "tiles_lemon", "f4ecd4", "f2dc9a", "e0b13e f6eed8 3f8f8c", tiles="tiles_bluewall", **BATH),
        "bedroom": look("toybox", "planks_honey", "f2e4c0", "d2703f", "1f4f50 d2563f f2c95c"),
    },
    "igloo": {
        "living": look("=tiles_iceblocks", "tiles_icefloor", "eaf5fa", "c95a6a", "2f5a7a c95a6a f4fbff", "8f4468 f0e4ea 5f9fc0", lower=0, ceiling="e4f1f7", tint=WARM),
        "hall": look("=tiles_iceblocks", "tiles_icefloor", "eaf5fa", "c95a6a", "2f5a7a 8f4468 f4fbff", lower=0, ceiling="e4f1f7", tint=WARM),
        "pantry": look("cocoa", "planks_ash", "ecdcc4", "c95a6a", "4a3226 d8b890 8f4468", lower=0),
        "sauna": look("=tiles_pine", "planks_honey", "b98450", "d8a669", "8a4a2a e8c890 c95a3a", lower=0, ceiling="d8a669", tint="Color(1, 0.56, 0.26, 1)"),
        "kitchen": look("frost", "tiles_icefloor", "f4fafc", "d0606a", "3f6f94 eaf4f8 d0606a"),
        "study": look("aurora", "planks_snow", "dcecec", "7a4a8a", "1f4a56 5fb8a0 f0e0a0"),
        "fish": look("=tiles_iceblocks", "tiles_icefloor", "e4f1f7", "3f6f94", "2f5a7a d0606a f4fbff", lower=0, ceiling="d4e8f2", tint=COOL, fill=.8),
        "bathroom": look("ice", "tiles_lake", "f4fafc", "dcecf4", "3f6f94 eaf4f8 d0606a", tiles="tiles_bluewall", **BATH),
        "bedroom": look("berry", "planks_snow", "f4e8ee", "5f86b0", "4a2440 c97a9a f4e8ee"),
    },
    "observatory": {
        "living": look("dusk", "planks_violet", "ecdcc8", "3f4f8a", "3a2a58 b0607a f2cf9c", "2a3560 7a8ac0 f0d890"),
        "hall": look("midnight", "tiles_star", "d9bd7a", "8a5fa0", "1a2248 5a4a94 e8c870", ceiling="8a90b8"),
        "kitchen": look("brass", "tiles_slate", "f0e2c0", "3f5f94", "2a3560 d8c090 b0607a"),
        "study": look("nebula", "planks_walnut", "d8b878", "3a4a8a", "2f2050 8a5fa0 f0d890", "1a2248 c0a878 5a4a94", ceiling="a098b8"),
        "bathroom": look("comet", "tiles_star", "ece4cc", "c8d4ec", "1a2248 a8b8e0 e8c870", tiles="tiles_nightwall", **BATH),
        "bedroom": look("comet", "planks_violet", "ecdfc4", "c98a5a", "1f3a5e 6f94c8 f0d890"),
        "map": look("brass", "planks_walnut", "f0dfb4", "2f3f7a", "1a2248 8a3f4a e8c870", ceiling="b8b0c0"),
        "star": look("midnight", "planks_violet", "c9a55a", "5a4a94", "1a2248 4a5ab0 f0d890", ceiling="2c386c", lower=0, tint=COOL),
    },
    "houseboat": {
        "saloon": look("buoy", "planks_honey", "f4ecd8", "c94f3f", "23425c f0e2c0 d0503f", "2f6f78 efe3c6 e0a04a", beams=True),
        "deck": look("foam", "planks_ash", "f6f0e0", "d0503f", "c94f3f f2e8d0 2f5f7f", "2f5f7f f2e8d0 c94f3f", lower=1),
        "galley": look("sand", "tiles_lemon", "f6efe0", "3f8f8a", "2f6a80 f2e6c8 d8604a"),
        "engine": look("brass", "planks_walnut", "b98f5a", "3f7d62", "2f4f46 b99a5a c9483c", beams=True, lower=0),
        "cabin": look("deep", "planks_walnut", "d8c49a", "c9803f", "7a2f2a e6c98a 23425c", ceiling="b8a47c", beams=True),
        "bathroom": look("foam", "tiles_lake", "f6f2e6", "e8a04a", "2f6a80 f2e6c8 e08a5a", tiles="tiles_bluewall", **BATH),
        "wheel": look("sea", "planks_deck", "f2ead6", "d0503f", "23425c d0503f f2ede0", "23425c e8d8b0 3f8f8a"),
    },
    "submarine": {
        "control": look("=tiles_plates", "planks_walnut", "e6dcb8", "c94f3f", "2f5b3c f0e6c4 c94f3f", "23425c f0e2c0 d9a23f", lower=0, ceiling="c3ccb4"),
        "tube": look("=tiles_plates", "tiles_grating", "d9cfa8", "c94f3f", "c94f3f f2e8d0 2f5b3c", "2f5b3c f0e6c4 d9a23f", lower=0, ceiling="b7c2aa"),
        "engine": look("=tiles_rustplates", "tiles_grating", "d8c08a", "3f7d62", "2f4f46 b99a5a c9483c", lower=0, ceiling="b9a88c"),
        "torpedo": look("=tiles_blueplates", "tiles_grating", "e4e0cc", "d9a23f", "23425c e8d8b0 c94f3f", lower=0, ceiling="b4c2c6"),
        "galley": look("sprout", "tiles_moss", "f4eed8", "c94f3f", "3f7d4a f2e6c8 d9a23f"),
        "pickles": look("=tiles_plates", "tiles_moss", "e6dcb8", "5a8a4a", "3f7d4a f2e6c8 c94f3f", lower=0),
        "bathroom": look("foam", "tiles_lake", "f4f0e0", "e8a04a", "2f6a80 f2e6c8 8fb060", tiles="tiles_subway", **BATH),
        "lookout": look("deep", "planks_walnut", "d8c49a", "c94f3f", "2f5b3c e6c98a c94f3f", ceiling="aebbaa"),
        "cabin": look("moss", "planks_walnut", "e6d8ac", "c9803f", "7a2f2a e6c98a 2f5b3c", ceiling="b8c0a0", beams=True),
    },
}


TEXT = {
    "townhouse": {
        "LivingRoom": (
            "E fireplace -1.5; E chimney -1.5 y1.2; @ sofa -.5 -1.5 a90; @ coffee_table .5 -1.5 a90; "
            "rug .1 -1.5 2.6x3.2; N low_bookcase 1.45; N:picture1 1.45 .6x.7; N floor_lamp -1.8; "
            "N plant_large -1.2 +.05; S piano -.9; @ piano_stool -.9 3.15; S:picture .1 .5x.6; S:lamp -1.95; "
            "S grandfather_clock 1.1; W armchair 2.2 +.1 a-15; W side_table 1.2; W:picture2 2.4 .8x.6; "
            "rug -.2 2.2 1.8x1.3; E settle .9; E:picture3 .9 .9x.5; E:lamp -3.4; "
        ),
        "Hallway": (
            "E console_table -1.6; E:mirror -1.6; E:lamp -.4; E:lamp -3; E:picture1 -2.4 .4x.5; E settle 3.0; "
            "E:coat_rail 2.95 1.3; rug .45 -.6 1.1x4.2; E dog_bed -3.1 +.05; "
        ),
        "Study": (
            "N desk -1.35 +.9 a180; @ office_chair -1.35 -2.5 a10; @ table_lamp_fixed -1.35 -1.8 y.75; "
            "N low_bookcase 1.45; N:picture3 1.45 .8x.5; E low_bookcase 2.05; E:picture1 2.05 .8x.6; "
            "S filing_cabinet -1.4; @ globe -.9 2.0; S armchair .2 +.1 a15; S floor_lamp 1.1; S:picture -.2 .9x.6; "
            "W half_cabinet 1.8; W:picture2 1.8 .6x.7; W:lamp -1.6; rug 0 .9 2.4x2.2; S:shield -1.4; "
        ),
        "Kitchen": (
            "N fridge -3.1; N stove -2.24; N hood -2.24 y1.5; N kitchen_counter -1.38; N kitchen_counter -.48; "
            "N wall_cabinet -1.0 y1.48; @ dining_table 1.9 -.2; @ dining_chair 1.4 -.95; @ dining_chair 2.4 -.95 a5; "
            "@ dining_chair 1.4 .55 a180; @ dining_chair 2.4 .55 a176; pendant 1.9 -.2; S kitchen_sideboard 0; "
            "S:picture2 0 .7x.5; S:towel_rail 1.3 .7; @ plant_large 3.3 -2; @ plant_large -3.3 1.95; "
            "rug -1.7 -1.2 2.4x.8; pendant -1.8 -.6 d.6; E:food_bowl 1.5; "
        ),
        "DiningRoom": (
            "@ long_table .1 -.6 a90; @ dining_chair -.75 -1.35 a90; @ dining_chair -.75 -.6 a94; "
            "@ dining_chair -.75 .15 a88; @ dining_chair .95 -1.35 a-90; @ dining_chair .95 -.6 a-86; "
            "@ dining_chair .95 .15 a-92; rug .1 -.6 2.9x3.6; chandelier .1 -.6; N kitchen_sideboard -.9; "
            "N:picture -.9 .9x.6; N grandfather_clock .6; N plant_large 1.6; W wardrobe 2.35; E dresser 2.3; "
            "E:mirror 2.3; E:lamp 1.2; W:picture3 .8 1.0x.6; "
        ),
        "Landing": (
            "E half_cabinet -1.0; E:picture2 -1.0 .8x.55; E:lamp .5; E blanket_chest .7; W:picture1 -1.4 .7x.9; "
            "W:picture 0 .7x.9; W:lamp -3.4; N:picture3 -.75 .5x.6; rug .45 -.8 1.1x3.6; S side_table -.95; "
            "E:lamp -3.2; E console_table -2.6; "
        ),
        "Bedroom": (
            "E bed -1.4; E nightstand -2.62; E nightstand -.18; E:lamp -2.62; E:lamp -.18; E:picture3 -1.4 1.1x.6; "
            "rug .1 -1.4 2.6x3.0; W wardrobe -1.9; W dresser -.2; W:mirror -.2; N plant_large -1.75; "
            "S blanket_chest -1.45; S armchair 1.38 a-35; W:picture1 .75 .4x.5; "
        ),
        "Bathroom": (
            "W bathtub -1.75; N bathroom_sink .3; N:mirror .3; N:lamp .95; N nightstand 1.75; E toilet -1.1; "
            "E washer 1.6; S half_cabinet -1.35; S:towel_rail -1.4 .9; W bath_stool .7; W low_bookcase 1.6; "
            "W:picture3 1.6 .5x.5; rug .1 -.9 1.5x.9; S plant_large 1.75; N:picture1 -.5 .5x.4; W:lamp .75; "
        ),
        "SewingRoom": (
            "W sewing_table -2.2; @ stool -1.2 -2.3; W:picture2 -2.2 .9x.6; N dress_form 1.4 +.2; "
            "@ dress_form 1.55 -2.2 a-30; E bookshelf -.75; E half_cabinet .93; E:picture .93 .6x.7; S wardrobe -1.3; "
            "S desk .7 +.0; S:picture1 .7 .6x.6; @ table_lamp_fixed .15 3.65 y.75; W blanket_chest 2.0; W:lamp 1.6; "
            "rug -.1 -1.7 2.4x1.8; rug -.2 1.6 2.0x1.4; pendant -.2 -1.4; N low_bookcase -1.5; N:picture3 -1.5 .7x.5; "
            "E:lamp -2.1; @ endless_scarf 0.15 1.15 a-45; @ ironing_board 0.05 -1.05; "
        ),
        "GuestRoom": (
            "N bed -2.12; N nightstand -3.31; N nightstand -.93; N:lamp -3.3; N:lamp -.93; N:picture3 -2.12 1.0x.6; "
            "rug -2.12 -1.0 2.6x2.0; S easel .4 +.15; S low_bookcase 1.55; S:picture 1.55 .7x.5; N plant_large 2.5; "
            "E dresser -1.5; E:mirror -1.5; @ rocking_chair 1.0 -1.5 a-30; W blanket_chest 1.5; "
            "@ toy_hoard 0.05 0.15 a90; "
        ),
    },
    "manor": {
        "LivingRoom": (
            "S fireplace -.4; S chimney -.4 y1.2; @ sofa -.4 .7; @ coffee_table -.4 1.75; rug -.4 1.4 3.4x2.4; "
            "@ armchair -1.95 1.9 a75; N bookshelf .7; E grandfather_clock -1.6; W indoor_topiary_goose -2.3; "
            "N floor_lamp 2.0; W half_cabinet 1.7; S:shield 1.2; S:shield -2.0; E low_bookcase 2.3; "
            "E:picture 2.3 .8x.6; E:lamp -.8; W:lamp -1.25; S side_table 2.1; rug .6 -1.7 1.9x1.0; "
            "E blanket_chest -2.5; "
        ),
        "Hallway": (
            "N indoor_bust .1; E armor -1.4; E armor 1.0; E console_table -.2; E:mirror -.2; E:lamp -.9; E:lamp .45; "
            "W settle 4.05; W:shield 4.05; S blanket_chest -1.3; S:coat_rail -1.4 1.3; S indoor_urn 1.4; "
            "chandelier .7 -.4 d.6; rug .7 2.7 2.0x3.2; rug .7 -1.6 2.0x3.6; E half_cabinet 4.0; E:picture3 4.0 .9x.7; "
        ),
        "Study": (
            "N bookshelf -1.97; N bookshelf 1.9; W bookshelf -2.0; E bookshelf -2.5; E bookshelf -.55; "
            "@ desk -.4 -.6 a180; @ office_chair -.4 -1.3 a-14; @ table_lamp_fixed -.4 -.55 y.75; rug -.4 -.7 3.0x2.2; "
            "@ globe 1.1 -.5; @ pool_table -.3 2.0 a90; pendant -.3 2.0; W armchair 3.2 +.15 a40; S display_case 1.0; "
            "S:picture3 2.0 1.0x.7; E:lamp .75; W:lamp -.8; S filing_cabinet 2.6; rug -.3 2.1 2.4x2.8; "
        ),
        "Kitchen": (
            "N stove .55; N hood .55 y1.5; N kitchen_counter 1.4; E kitchen_sink -1.5; S kitchen_counter 1.6; "
            "S kitchen_counter .7; S fridge -.21; S wall_cabinet 1.2 y1.48; @ dining_table -.1 .55; "
            "@ dining_chair -.55 -.2; @ dining_chair .4 -.2 a6; @ dining_chair -.55 1.3 a180; "
            "@ dining_chair .4 1.3 a176; pendant -.1 .55 d.7; W kitchen_sideboard 1.7; W:picture2 1.7 .7x.5; "
            "W:lamp -1.0; E:towel_rail -1.5 .6; rug .8 -1.4 1.9x.8; "
        ),
        "Conservatory": (
            "@ indoor_fountain .45 0; N planter 1.0; S planter 1.0; E plant_large -2.08; E plant_large 2.08; N:lamp .4; "
            "S:lamp .4; W half_cabinet 1.5; W:picture 1.5 .7x.5; W blanket_chest -1.6; pendant .45 0 d.45; E stool 0; "
        ),
        "Bathroom": (
            "E bathtub -1.2; W bathroom_sink -1.3; W:mirror -1.3; W:lamp -.6; W toilet -.2; E washer .45; "
            "W nightstand .75; E half_cabinet 1.5; E:towel_rail 1.45 .9; rug 0 -.9 .8x1.4; W:picture3 1.3 .6x.5; "
            "W bath_stool 1.5; E:lamp .2; N plant_large -1.1; "
        ),
        "DiningRoom": (
            "@ long_table .5 -.35; @ dining_chair -.35 -1.22; @ dining_chair .5 -1.22 a4; "
            "@ dining_chair 1.35 -1.22 a-4; @ dining_chair -.35 .52 a180; @ dining_chair .5 .52 a184; "
            "@ dining_chair 1.35 .52 a176; rug .5 -.35 3.6x2.5; chandelier .5 -.35; E fireplace 0; E chimney 0 y1.2; "
            "N kitchen_sideboard -1.2; N:picture1 -1.2 1.0x.7; W half_cabinet -.6; W:picture3 -.6 .9x.6; W:lamp .5; "
            "S kitchen_sideboard 1.7; S:shield 1.7; N indoor_urn 2.5; N:lamp -2.1; S:lamp 2.8; N armor -2.7; "
        ),
        "Gallery": (
            "N indoor_topiary_goose -.6; E half_cabinet -.4; E:picture1 -.4 1.0x.8; E console_table 4.05; "
            "E:mirror 4.05; E:lamp .6; E:lamp -1.55; W:picture -2.3 .8x.9; W:picture3 -.4 1.0x.7; W:lamp -1.6; "
            "W:lamp .9; S blanket_chest -1.5; S:shield -1.75; N armor 1.6; N:lamp .5; rug .7 -.6 1.7x4.0; "
            "rug .3 3.2 2.4x1.4; chandelier .7 .2 d.5; E blanket_chest 1.0; "
        ),
        "Bedroom": (
            "E bed -1.5; E nightstand -2.7; E nightstand -.3; E:lamp -2.7; E:lamp -.3; E:picture1 -1.5 1.0x.7; "
            "rug .2 -1.5 2.8x2.8; W wardrobe -2.3; W dresser 2.1; W:mirror 2.1; N:picture3 .8 .8x.6; "
            "S blanket_chest -1.6; S:lamp -1.1; S armchair 2.0 a-25; W:lamp 1.25; rug -.6 1.5 2.0x1.4; "
            "pendant -.6 1.2 d.5; @ goose_throne 0.1 1.15 a180; "
        ),
        "EggRoom": (
            "@ goose_nest .1 -.7; rug .1 -.7 3.0x3.0; pendant .1 -.7 d.6; N bookshelf -1.95; N low_bookcase 1.5; "
            "N:picture1 1.5 .9x.7; E display_case -3.2; E wardrobe -1.6; E half_cabinet .5; E:picture .5 .8x.6; "
            "W rocking_chair -1.6 a20; W half_cabinet 2.75; W:picture3 2.75 .9x.6; S toy_blocks -2.3; "
            "S low_bookcase .6; S:shield .6; E:lamp -.4; W:lamp .2; W:lamp -2.6; S:lamp 1.6; rug 0 2.4 2.2x1.4; "
            "S side_table 2.3; E:lamp 3.2; @ egg_school -0.6 1.75; "
        ),
        "MusicRoom": (
            "N piano -.6; @ piano_stool -.6 -1.75; N:picture1 -.6 1.0x.7 y1.85; N harp 1.4 a35; N:lamp .4; "
            "E half_cabinet -1.7; E:picture3 -1.7 .8x.6; E desk 1.75; S blanket_chest -1.45; S:picture -1.4 .9x.6; "
            "W low_bookcase -1.5; W:picture -1.5 .7x.6; W side_table 1.4; W:lamp 1.0; E:lamp .95; rug .2 .1 2.6x2.0; "
            "chandelier .2 .1 d.5; S:lamp 1.15; @ goose_band 0.25 -0.25 a180; "
        ),
    },
    "lighthouse": {
        "LivingRoom": (
            "E fireplace 2.15; E chimney 2.15 y1.2; @ sofa .95 1.3 a90; @ coffee_table 2.0 1.3 a90; "
            "rug 1.65 1.4 2.8x2.6; N:net -1.15 1.6; N indoor_lobster_pot -1.5; N floor_lamp 1.6; W settle -1.7; "
            "W:life_ring -1.7; W grandfather_clock -.55; N desk .7; N:ship_wheel .7; @ office_chair .7 -2.1 a190; "
            "@ table_lamp_fixed .2 -2.85 y.75; S half_cabinet .4; S:picture1 .4 .9x.6; W armchair 2.35 a50; "
            "S:picture3 -2.6 1.0x.6; W:lamp 1.7; rug -2.0 .9 2.0x1.8; pendant -1.9 .3; E:picture3 -1.4 .8x.6; "
            "E half_cabinet -1.4; @ captain_fish 1.75 -0.85 a180; @ bottle_post -1.05 -0.55 a90; "
        ),
        "Kitchen": (
            "W kitchen_counter -2.7; W stove -1.85; W hood -1.85 y1.5; W kitchen_counter -.99; E fridge -2.3; "
            "E kitchen_sideboard -1.0; E:picture3 -1.0 .8x.5; S dining_table 0 +.35; @ dining_chair -.45 1.6; "
            "@ dining_chair .45 1.6 a4; @ dining_chair -1.1 2.4 a90; @ dining_chair 1.1 2.4 a-90; pendant 0 2.4; "
            "W:lamp 1.6; E:life_ring 2.0; W plant_large 1.35; rug -.2 -1.4 1.0x2.2; E:lamp -.35; S:picture2 0 .7x.5; "
            "pendant 0 -1.3 d.6; "
        ),
        "Hallway": (
            "S indoor_anchor .6; S:life_ring 1.35; S console_table 2.6; S:mirror 2.6; S:lamp 1.95; S:lamp -.0; "
            "W blanket_chest 0; W:picture3 0 1.0x.6; E side_table .9; E:picture3 .3 .7x.5; S low_bookcase -2.55; "
            "S:picture1 -2.55 .7x.5; rug -1.0 .55 5.6x1.0; rug 4.2 0 1.6x1.4; N:lamp 5.3; S:picture 3.4 .4x.5; "
            "E:lamp 1.0; E stool -.6; "
        ),
        "Study": (
            "@ chart_table 0 0; W desk -1.6; @ office_chair -1.15 -1.6 a-100; @ table_lamp_fixed -2.0 -2.1 y.75; "
            "E bookshelf -1.2; E:lamp 0; N globe 1.6 +.05; S low_bookcase -1.5; S:ship_wheel -1.5; "
            "W filing_cabinet 1.6; S grandfather_clock 1.5; rug 0 .1 2.8x2.2; pendant 0 0 d.75; W:picture3 1.7 .9x.6; "
        ),
        "Bathroom": (
            "S bathtub 0; W bathroom_sink -1.3; W:mirror -1.3; W:lamp -.65; E toilet -1.7; E washer -.7; "
            "N nightstand -1.15; W half_cabinet -.2; E:towel_rail -1.1 .8; rug 0 -.7 .9x1.6; S:picture3 .1 .8x.5; "
            "E bath_stool -.05; W:picture3 -.05 .5x.4; S:lamp 1.0; "
        ),
        "BoatRoom": (
            "W indoor_boat -1.1 a-90; W:net -1.2 1.5; N:life_ring .9; E indoor_anchor 1.75; N half_cabinet .85; "
            "N:lamp .3; N:picture3 -.6 .9x.5; W:lamp .1; E:lamp 1.3; pendant -.2 -.4 d.6; S:life_ring -1.15; "
            "E low_bookcase -1.3; E:ship_wheel -1.2; S nightstand -1.0; "
        ),
        "Landing": (
            "N half_cabinet 2.2; N:picture3 2.2 1.0x.6; N:lamp 1.4; W stool .95; N:picture1 -1.0 .8x.6; "
            "S low_bookcase 0; S:life_ring 0; S:lamp -1.2; S:lamp 1.2; N plant_large 3.6; E:lamp 1.1; "
            "rug .4 .75 3.4x.9; S blanket_chest 1.15; S bath_stool -1.2; "
        ),
        "Bedroom": (
            "S bed .1; S nightstand -1.1; S nightstand 1.3; S:lamp -1.1; S:lamp 1.3; S:picture3 .1 1.0x.6; "
            "rug .1 1.8 2.6x2.0; W wardrobe -1.9; E dresser -1.1; E:mirror -1.1; E blanket_chest .2; "
            "E:picture3 .2 .7x.5; W:life_ring 1.4; N low_bookcase .8; N:ship_wheel .9; W:lamp -.95; "
            "@ octopus_chest 0.05 -0.15 a180; "
        ),
        "LampRoom": (
            "@ big_lens 0 .2; W bookshelf -.6; W:lamp -2.0; W half_cabinet -2.3; W:picture3 -2.6 .8x.5; "
            "E chart_table -2.3; E:star_chart -2.3 1.4; W globe 2.7; E desk 2.3; E:ship_wheel 2.3; S:lamp -1.4; "
            "rug 0 .2 2.4x2.4; N blanket_chest -.95; N:picture3 -.95 .8x.6; @ stool .9 2.3; E:lamp 1.3; "
        ),
    },
    "mansion": {
        "LivingRoom": (
            "E fireplace -1.6; E chimney -1.6 y1.2; @ sofa -.4 -1.6 a90; @ coffee_table .75 -1.6 a90; "
            "rug .5 -1.6 3.4x3.4; W bookshelf -3.2; W grandfather_clock .5; S piano -1.2; @ piano_stool -1.2 3.7; "
            "S:picture -1.2 1.2x.7; S indoor_bust 1.85; S:lamp .2; S side_table .3; N low_bookcase 1.3; "
            "N:picture1 1.3 1.0x.7; chandelier .3 -1.5; W console_table 3.6; W:mirror 3.6; E:lamp .3; "
            "N plant_large -1.6; E:lamp -3.4; rug -.9 2.3 2.0x1.6; E half_cabinet 3.75; E blanket_chest .4; "
            "W:lamp -2.1; E:picture3 3.75 .8x.6; "
        ),
        "Hallway": (
            "W armor -3.6; W armor -.55; W console_table -1.9; W:mirror -1.9; W:lamp -2.8; W:lamp -1.02; "
            "N display_case -.3; N:shield -.3 y2.1; S settle -1.65; S:coat_rail -1.65 1.5; S indoor_urn 1.0; "
            "S indoor_bust 1.9; chandelier -.6 -.2 d.6; rug -.35 2.0 2.2x3.6; rug -.35 -2.2 2.4x3.4; W:shield 3.7; "
            "S:lamp 1.0; W half_cabinet 3.75; W:picture1 .45 .8x.9; W blanket_chest .45; N:lamp .4; "
            "@ gold_dog -0.25 -1.15 a180; "
        ),
        "Kitchen": (
            "E kitchen_counter -4.0; E kitchen_counter -3.1; E stove -2.25; E hood -2.25 y1.5; E kitchen_counter -1.4; "
            "E kitchen_counter -.5; E wall_cabinet -3.5 y1.48; W fridge 2.0; @ island -.3 -1.4 a90; pendant -.3 -1.4; "
            "W kitchen_sideboard .4; W:picture2 .4 1.0x.6; @ dining_table .5 3.0 a90; @ dining_chair -.25 2.6 a90; "
            "@ dining_chair -.25 3.4 a86; @ dining_chair 1.25 2.6 a-90; @ dining_chair 1.25 3.4 a-94; pendant .5 3.0; "
            "rug .5 -1.9 1.0x3.0; S:picture 0 1.0x.6; E:towel_rail 2.3 .8; W:lamp -.8; N:lamp 1.2; W low_bookcase -1.9; "
            "W:picture3 -1.9 .9x.6; "
        ),
        "Study": (
            "N bookshelf -2.6; N bookshelf 2.0; @ desk -.9 -.9 a180; @ office_chair -.9 -1.6 a14; "
            "@ table_lamp_fixed -.9 -.85 y.75; rug -.9 -.9 3.0x2.2; W armchair 1.7 +.1 a40; S fireplace .5; "
            "S chimney .5 y1.2; @ pool_table 1.8 -.1 a90; pendant 1.8 -.1; S:shield -2.95; E:picture 1.5 .9x.6; "
            "E low_bookcase 1.7; E filing_cabinet -1.4; @ globe .2 -1.9; W half_cabinet -1.4; W:picture1 -1.4 1.0x.7; "
            "E:lamp -1.2; N:lamp -1.25; W:lamp 1.4; N grandfather_clock 3.3; "
        ),
        "DiningRoom": (
            "@ long_table 0 -.35; @ dining_chair -.85 -1.2; @ dining_chair 0 -1.2 a4; @ dining_chair .85 -1.2 a-4; "
            "@ dining_chair -.85 .5 a180; @ dining_chair 0 .5 a184; @ dining_chair .85 .5 a176; "
            "@ dining_chair -1.65 -.35 a90; @ dining_chair 1.65 -.35 a-90; rug 0 -.35 4.4x2.6; chandelier -.0 -.35; "
            "W armor -1.9; E fireplace 0; E chimney 0 y1.2; E indoor_urn -1.6; E indoor_urn 1.6; N kitchen_sideboard 0; "
            "N:picture 0 1.2x.7; S kitchen_sideboard 0; S:mirror 0; S:lamp -.8; S:lamp .8; N:lamp -3.3; S armor 3.2; "
            "S:shield -3.2; W half_cabinet 1.7; W:picture3 1.7 .9x.6; N:lamp 3.3; @ woof_table 1.85 0.65; "
        ),
        "Gallery": (
            "E indoor_bust 3.0; W console_table 0; W:picture3 0 1.0x.7; W armor -2.0; W:lamp -1.0; W:lamp .95; "
            "W:picture1 -3.2 .9x1.0; N settle 1.3; N:picture 1.3 1.2x.8; S low_bookcase .8; S:picture2 .8 .9x.7; "
            "S indoor_urn 1.9; E:picture 0 1.0x.9; E:picture1 -1.5 .7x.9; E:lamp -.8; E:lamp 1.4; "
            "chandelier -.8 -.4 d.5; rug -1.2 -.6 2.2x4.6; rug -.8 3.2 2.6x1.6; W half_cabinet -3.5; N:lamp 2.4; "
            "S:lamp 2.4; @ chip_vault -2.55 3.95 a90; "
        ),
        "Bedroom": (
            "E bed -1.6; E nightstand -2.85; E nightstand -.35; E:lamp -2.85; E:lamp -.35; E:picture1 -1.6 1.2x.8; "
            "rug 1.0 -1.6 3.0x3.2; W wardrobe -3.4; W wardrobe -1.95; W dresser -.4; W:mirror -.4; N low_bookcase 1.3; "
            "N:picture 1.3 .9x.6; @ sofa -.9 1.0; @ coffee_table -.9 2.1; rug -.9 1.9 3.0x2.2; "
            "S armchair 1.9 +.15 a-30; S side_table .95; W half_cabinet 3.4; W:picture3 3.4 .8x.6; S floor_lamp -2.0; "
            "chandelier 0 .6 d.5; E blanket_chest .6; N plant_large -1.7; E:lamp 3.4; "
        ),
        "GuestRoom": (
            "E bed -1.6; E nightstand -2.8; E nightstand -.4; E:lamp -2.8; E:lamp -.4; E:picture3 -1.6 1.1x.7; "
            "rug .2 -1.6 2.8x2.8; W wardrobe -1.6; W dresser -.1; W:mirror -.1; W bookshelf 2.0; W:lamp .9; "
            "@ rocking_chair .9 2.3 a-120; @ side_table 1.3 3.2; W easel 3.7 +.15; rug .5 2.6 2.2x2.0; "
            "S plant_large 1.6; E low_bookcase 3.0; E:picture 3.0 .8x.6; pendant .4 2.6; "
        ),
        "Bathroom": (
            "@ hot_tub -1.7 -1.3; N indoor_golden_toilet 1.4; N:picture1 1.4 .7x.8; W bathroom_sink .7; W:mirror .7; "
            "W bathroom_sink 1.7; W:mirror 1.7; W:lamp 1.2 y2.1; W:lamp -.1; S dresser 1.5; S:picture3 1.5 1.0x.6; "
            "E column -1.6; E:lamp -1.1; S:towel_rail -2.1 1.0; E washer 1.7; @ bath_stool -.35 -1.5; "
            "rug .2 -.2 2.2x1.5; S half_cabinet -2.2; chandelier .2 .2 d.45; S plant_large 2.65; N nightstand 2.0; "
        ),
        "Ballroom": (
            "E piano 1.9; @ piano_stool 4.0 1.9; E:picture 1.9 1.0x.6; @ harp 3.4 -1.9 a-40; N column -.6; N column .6; "
            "N:mirror 0; S column -1.8; S column 1.5; S console_table -.2; S:picture1 -.2 1.0x.9; chandelier -1.7 0; "
            "chandelier 1.9 0; rug .1 -.1 5.6x3.0; W indoor_bust -1.8; N settle -3.9; W half_cabinet 1.95; "
            "W:picture1 1.95 .9x.7; N:lamp -3.4; S:lamp -.95; S:lamp .85; N:picture3 -4.2 .8x.6; S:picture3 4.0 .9x.6; "
            "E:lamp 1.15; W:lamp 1.0; @ glass_tower 1.45 0.55 a90; "
        ),
    },
    "toyworks": {
        "LivingRoom": (
            "S fireplace -.6; S chimney -.6 y1.2; @ sofa -.6 -.3; @ coffee_table -.6 .85; rug -.6 .7 3.2x2.6; "
            "@ armchair -2.1 .95 a85; E rocking_horse 1.3 a30 +.15; S grandfather_clock 1.1; N bookshelf 1.4; "
            "N:lamp .15; W low_bookcase 2.1; W:picture2 2.1 .9x.6; W floor_lamp -2.4; E:picture1 1.4 .7x.8; "
            "S side_table 1.9; S:bunting -.6 3.0; W blanket_chest -1.6; W:picture -1.6 .8x.6; E:lamp -1.2; S:lamp 1.9; "
            "E half_cabinet -1.75; "
        ),
        "Hallway": (
            "@ shop_counter .9 -.3 a180; @ stool .9 -1.0; W indoor_nutcracker -1.6; W toy_shelf 1.5; E toy_shelf 1.45; "
            "S indoor_nutcracker -1.2; S indoor_nutcracker .9; E toy_blocks -1.6; N:bunting 0 5.2; S:bunting 0 5.2; "
            "N:lamp -.4; S:lamp -2.0; S:lamp 1.7; pendant .9 -.3 d.6; S indoor_parcels 1.88; S blanket_chest -2.2; "
            "rug -.2 1.6 2.6x1.6; E:lamp -1.2; @ jack_box 1.25 1.05 a180; "
        ),
        "Kitchen": (
            "E kitchen_counter -2.35; E stove -1.5; E hood -1.5 y1.5; E kitchen_counter -.65; S kitchen_sideboard -1.1; "
            "S:picture2 -1.1 .8x.5; @ dining_table .4 1.25; @ dining_chair -.05 .5; @ dining_chair .85 .5 a5; "
            "@ dining_chair -.05 2.0 a180; @ dining_chair .85 2.0 a175; pendant .4 1.25; W fridge -1.8; "
            "W:picture1 1.6 .8x.6; E:lamp 1.7; rug .4 -1.4 1.0x2.0; N:lamp 1.0; W:lamp -1.05; S plant_large 1.6; "
            "E wall_cabinet -2.35 y1.48; W:bunting 1.7 2.0; "
        ),
        "Workshop": (
            "@ conveyor -.4 .2; W workbench 2.1; W:pegboard 2.1 1.7; N workbench -2.4; N:pegboard -2.4 1.7; "
            "N workbench 2.6; N:pegboard 2.6 1.6; @ stool -2.3 -2.4; @ stool 2.5 -2.4; S toy_shelf .5; "
            "E:chalkboard .5 1.6; S indoor_nutcracker 1.75; W indoor_parcels -2.2; E filing_cabinet .1; "
            "pendant -1.4 .2 d.7; pendant .6 .2 d.7; pendant 0 -2.4 d.6; S:lamp -.8; W:lamp 3.4; S:bunting -.2 2.2; "
            "@ rocking_horse 1.9 -.8 a-50; @ island -.6 2.1; rug .0 -2.3 2.6x1.2; W:lamp -2.8; "
            "@ pizza_train -0.2 -1.75 a-90; "
        ),
        "Study": (
            "N desk -.6; @ office_chair -.6 -.65 a170; @ table_lamp_fixed -1.1 -1.5 y.75; N:chalkboard -.6 1.5; "
            "E half_cabinet -1.0; E:picture2 -1.0 .8x.6; S low_bookcase 1.35; S:picture 1.35 .7x.5; S toy_blocks -1.5; "
            "W:lamp -1.1; S:lamp .75 y2.2; rug 0 .3 2.0x1.4; pendant .1 .4; W stool -1.0; "
        ),
        "Bathroom": (
            "S bathtub -1.0; W bathroom_sink -1.0; W:mirror -1.0; W:lamp -1.55; N toilet .3; N washer 1.3; "
            "S half_cabinet .8; S:picture2 -1.0 .8x.5; S:towel_rail .8 .9; E nightstand -1.0; E:lamp -.5; "
            "rug -.1 .1 1.6x.9; S bath_stool 1.8; S:lamp 0; "
        ),
        "Bedroom": (
            "E bed -2.2; E floor_lamp -3.45; E nightstand -.95; E:lamp -.95; E:picture1 -2.2 1.0x.7; "
            "rug .3 -2.2 2.4x2.8; W wardrobe .1; W low_bookcase 1.4; W:picture 1.4 .7x.5; E dresser 1.85; "
            "E:mirror 1.85; E blanket_chest 3.1; E:lamp 1.25; W:bunting 1.0 1.8; N plant_large -1.4; "
            "W:picture2 -3.0 .8x.6; rug .2 1.6 1.6x1.4; @ bear_hospital 0.15 1.65 a-90; "
        ),
    },
    "igloo": {
        "LivingRoom": (
            "N iron_stove 1.6; @ sofa -1.0 -1.2; @ ice_table -1.0 -.1; @ armchair .5 -.2 a-95; @ armchair -2.45 0 a90; "
            "rug -1.0 -.3 3.8x2.8; E ice_goose .3; S indoor_snowman -2.9; S bookshelf 2.6; N blanket_chest -2.2; "
            "N:picture3 -2.2 1.0x.6; W half_cabinet -1.4; W:picture1 -1.4 .8x.6; W:lamp 1.5; S low_bookcase -1.6; "
            "S:lamp -2.3; N:lamp -1.3; N floor_lamp 2.9; E:lamp .3; chandelier 0 -.2 d.5; W side_table 1.5; "
            "S:picture2 -1.6 .7x.5; rug 2.0 1.0 1.8x1.2; "
        ),
        "Hallway": (
            "W console_table .9; W:coat_rail .9 1.3; E:lamp .6; E half_cabinet .95; E:picture1 1.35 .4x.5; "
            "rug 0 -.6 1.0x1.6; "
        ),
        "Pantry": (
            "S kitchen_sideboard 0; N low_bookcase -.4; E half_cabinet .7; E:lamp .3; S:lamp -.6; S:picture3 .2 .7x.5; "
            "W blanket_chest .7; N:lamp .3 y2.2; W:net .88 1.2; rug 0 0 .8x1.0; "
        ),
        "Sauna": (
            "S sauna_bench 0; N sauna_stove 0; W bath_stool .5; E nightstand .4; E:lamp .4; W:towel_rail .5 .7; "
            "N:lamp .75; "
        ),
        "Kitchen": (
            "W kitchen_counter -3.6; W stove -2.75; W hood -2.75 y1.5; W kitchen_counter -1.9; W kitchen_counter -1.0; "
            "W wall_cabinet -1.7 y1.48; N fridge 1.0; @ dining_table -.2 2.2; @ dining_chair -.6 1.45; "
            "@ dining_chair .2 1.45 a5; @ dining_chair -.6 2.95 a180; @ dining_chair .2 2.95 a176; "
            "@ dining_chair -1.3 2.2 a90; rug -.2 2.2 2.6x2.2; pendant -.2 2.2; E kitchen_sideboard -.5; "
            "E:picture3 -.5 1.0x.6; S blanket_chest -.6; S:picture1 -.6 .8x.6; E:lamp .5; N:lamp .25; "
            "rug -.7 -2.0 1.0x2.4; E plant_large 3.6; W fish_barrel 3.4; W:lamp 2.0; pendant -.1 -1.5 d.6; "
            "@ warm_box 0.05 -1.15 a135; "
        ),
        "Study": (
            "E low_bookcase 1.6; E:picture3 1.6 .8x.6; @ desk -.5 -.4 a180; @ office_chair -.5 -1.1 a12; "
            "@ table_lamp_fixed -.5 -.35 y.75; rug -.5 -.5 2.6x2.0; E half_cabinet -1.5; E:picture1 -1.5 .9x.6; "
            "W low_bookcase 1.7; W:picture3 1.7 .8x.5; N globe 1.0 +.05; S filing_cabinet .5; S:lamp .3; "
            "W ice_goose -1.75; E:lamp -.85; N:lamp 1.4; S:picture2 1.0 .6x.5; W:lamp .95; "
        ),
        "FishingRoom": (
            "@ ice_hole -1.8 -.1; @ ice_hole 1.8 -.1; @ stool -2.75 -.5; @ stool 2.75 -.5; N fish_barrel 0; "
            "S blanket_chest -1.6; S:net -2.02 1.5; S low_bookcase 1.7; S:picture3 1.7 .9x.6; S:life_ring 2.7; "
            "N:lamp -.5; N:lamp .5; S:lamp -1.05; E low_bookcase -1.1; E:picture3 -1.0 .9x.6; W half_cabinet -1.0; "
            "W:life_ring -1.0; E:lamp -.25; S side_table 3.1; S fish_barrel -3.2; @ penguin_queue -0.45 -0.25; "
        ),
        "Bathroom": (
            "@ hot_tub .75 2.0; N bathroom_sink .2; N:mirror .2; N:lamp .85; N nightstand 1.5; E toilet -1.7; "
            "W washer -.6; S nightstand -.7; S:towel_rail -.8 .9; W dresser 2.1; W:picture3 2.1 .8x.5; S:lamp .3; "
            "E:lamp -1.2; rug -.3 -.9 1.4x1.0; W:lamp -.2; N plant_large -1.5; @ bath_stool -.6 .9; "
            "E:picture1 2.0 .7x.5; "
        ),
        "Bedroom": (
            "E bed -2.1; E nightstand -3.35; E nightstand -.85; E:lamp -3.35; E:lamp -.85; E:picture3 -2.1 1.0x.7; "
            "rug .3 -2.1 2.4x2.8; W wardrobe .6; S dresser .9; S:mirror .9; S blanket_chest -.9; S:picture1 -.9 .8x.6; "
            "N low_bookcase -1.0; N:picture2 -1.0 .7x.5; E:lamp 2.3; W:lamp -2.4; rug .2 1.9 1.6x1.4; W:lamp 1.5; "
            "@ snowball_stash 1.25 1.95 a180; "
        ),
    },
    "observatory": {
        "LivingRoom": (
            "E fireplace -1.2; E chimney -1.2 y1.2; @ sofa -.7 -1.2 a90; @ coffee_table .4 -1.2 a90; "
            "rug .1 -1.2 3.0x3.0; W bookshelf -2.6; S piano -.5; @ piano_stool -.5 2.85; S telescope 1.0 +.1; "
            "W armchair 2.85 a20; W orrery 1.8; N low_bookcase 1.4; N:picture3 1.4 .9x.6; planets .2 1.0; E:lamp .3; "
            "S:lamp .2; N floor_lamp -1.4; E blanket_chest .7; E:picture .9 .8x.6; rug -.4 2.0 2.0x1.4; "
            "S grandfather_clock 2.1; N:lamp .7; W:lamp -1.2; "
        ),
        "Hallway": (
            "planets 1.0 1.4 d.5; E half_cabinet -1.6; E:star_chart -1.8 1.5; E console_table 1.8; E:mirror 1.8; "
            "E:lamp 1.2; E:lamp -.85; S settle -1.6; S:coat_rail -1.6 1.4; S globe 1.4; N:lamp -.1; rug .1 1.6 2.0x3.6; "
            "rug .6 -2.0 2.2x1.8; E:picture3 3.0 .7x.6; S:lamp .95; E globe 3.2; "
        ),
        "Kitchen": (
            "E kitchen_counter -3.25; E stove -2.4; E hood -2.4 y1.5; E kitchen_counter -1.54; "
            "E wall_cabinet -3.25 y1.48; W fridge -1.4; W kitchen_sideboard -2.6; W:picture2 -2.6 .9x.6; "
            "@ dining_table .3 2.2; @ dining_chair -.15 1.45; @ dining_chair .75 1.45 a5; "
            "@ dining_chair -.15 2.95 a180; @ dining_chair .75 2.95 a176; rug .3 2.2 2.4x2.2; pendant .3 2.2; "
            "W:star_chart 2.0 1.3; rug .6 -2.3 1.0x2.0; pendant .2 -2.0 d.6; S:picture3 .3 .9x.6; E:lamp 1.8; "
            "S plant_large 1.7; @ moon_cheese 0.05 -0.15; "
        ),
        "Study": (
            "N bookshelf -2.4; @ desk -.3 -.3 a180; @ office_chair -.3 -1.0 a-10; @ table_lamp_fixed -.3 -.25 y.75; "
            "rug -.3 -.4 3.0x2.2; W half_cabinet -1.7; W:picture3 -1.7 .9x.6; W telescope 1.7; S:chalkboard .7 1.8; "
            "S low_bookcase .1; S low_bookcase 1.35; E orrery -1.7; E filing_cabinet 1.4; @ globe 1.6 -.2; "
            "S filing_cabinet -3.2; planets 1.7 -.6 d.45; E:lamp .95; W:lamp 1.0; S:lamp -.5; N:lamp -1.2; "
            "N low_bookcase 2.6; @ washer_rocket 0.05 1.25 a90; "
        ),
        "Bathroom": (
            "E bathtub -1.9; W bathroom_sink -1.6; W:mirror -1.6; W:lamp -.9; W toilet 1.2; E washer 1.1; "
            "E half_cabinet 2.1; E:towel_rail 2.1 .9; N nightstand -1.1; W nightstand 2.0; W:star_chart 1.8 1.2; "
            "rug 0 -1.6 .9x1.4; E:lamp .95; W bath_stool 2.6; rug .1 1.4 .9x1.2; E:picture3 -1.9 .9x.5; "
        ),
        "Bedroom": (
            "N bed .2; N nightstand -1.0; N nightstand 1.4; N:lamp -1.0; N:lamp 1.4; N:picture1 .2 1.1x.7 y1.75; "
            "rug .2 -1.6 2.8x2.2; W wardrobe 1.7; E dresser 1.75; E:mirror 1.75; S blanket_chest 1.0; "
            "S:picture3 1.0 .8x.6; E:lamp 1.1; W:picture -1.6 .8x.6; planets .3 .8 d.45; W low_bookcase -1.4; "
            "@ suitcase_alien 1.52 0.7; "
        ),
        "MapRoom": (
            "@ chart_table .9 .3 a90; E desk -1.5; E:star_chart -1.5 1.4; @ office_chair 1.55 -1.5 a95; "
            "@ table_lamp_fixed 2.2 -2.05 y.75; N low_bookcase 1.9; N:picture3 1.9 .8x.6; E bookshelf 2.5; S globe 1.5; "
            "W:picture 0 1.0x.7; W:picture3 -1.5 1.0x.7; W:lamp -.7; W half_cabinet 2.7; W:picture2 2.7 .9x.6; "
            "W:lamp 1.7; planets .7 .3 d.45; rug .8 .3 2.6x2.8; N:lamp -.7; E:lamp -2.6; S:lamp 1.0; "
        ),
        "StarRoom": (
            "@ star_telescope 0 -.3; N low_bookcase -1.6; N:star_chart -1.5 1.5; N low_bookcase 1.6; "
            "N:star_chart 1.5 1.5; E orrery 1.7; W chart_table 1.8; W:picture3 1.8 1.0x.6; E:lamp 1.4; W:lamp -1.4; "
            "E half_cabinet -1.8; E:picture2 -1.8 .8x.6; S low_bookcase -1.15; S:chalkboard -1.35 1.5; S:lamp 1.8; "
            "rug 0 -.3 3.0x3.0; planets 1.4 1.2 d.35; W blanket_chest -1.88; S stool 1.6; N:lamp 0; "
        ),
    },
    "houseboat": {
        "LivingRoom": (
            "N lifeboat_sofa -1.3; @ coffee_table -1.2 -1.45; rug -1.1 -1.6 2.9x2.4; N:porthole -2.2; N:porthole -.35; "
            "N half_cabinet 1.4; E iron_stove -2.1; @ armchair 1.0 -1.6 a-60; E bottle_boat -.6; "
            "S land_patch 1.9; W desk 2.5; @ office_chair -1.75 2.5 a-100; W:ship_wheel 2.5; W:lamp -.1; "
            "lantern -.9 -1.6; lantern .6 1.4; rug .4 1.6 2.0x2.0; E:life_ring 2.4; @ parrot_perch .28 -3.1 a-14; "
            "S:lamp -1.5; E:lamp .2; "
        ),
        "Hallway": (
            "W herring_barrel 0; N console_table -2.4; N:mirror -2.4; S settle -3.1; S:life_ring -3.1; washing -2.4 .1 3.2; "
            "S blanket_chest .5; S:picture3 .5 .9x.6; N low_bookcase 1.5; N:picture3 1.5 1.0x.6; S:ship_bell 1.65; N:lamp .5; N:lamp 2.6; "
            "N:lamp -5.4; N stool 5.6; N:picture1 5.6 .5x.6; S:lamp 4.6; rug -3.2 0 3.6x1.1; rug 4.2 .1 2.2x1.2; S side_table 4.3; "
        ),
        "Kitchen": (
            "W kitchen_counter -1.35; W stove -.45; W hood -.45 y1.5; N kitchen_sideboard -.2; N:picture2 -.2 .8x.6; E half_cabinet .9; "
            "E:picture3 .9 .7x.5; W fridge 1.36; W kitchen_counter .45; lantern 0 .1; rug .2 .2 1.4x1.8; N:lamp -1.2; E:lamp 1.6; "
        ),
        "EngineRoom": (
            "N ship_engine -.65; W half_cabinet .5; W:pegboard .5 1.4; W:porthole -.95; S filing_cabinet -1.0; E washer .4; lantern .1 .1; "
            "washing -.4 .9 1.6; E:lamp -.2; rug .3 .6 1.6x1.2; "
        ),
        "Bedroom": (
            "N hammock -1.35; N dresser .5; N:mirror .5; S wardrobe -.2; N nightstand 1.5; N:porthole 1.45; N:lamp -.25; "
            "rug .8 .3 1.4x2.2; lantern .7 .1; E:life_ring 1.2; W:lamp 1.2; "
        ),
        "Bathroom": (
            "N bathtub -.9; W bathroom_sink 1.0; W:mirror 1.0; S:lamp -1.2; S toilet -.5; E nightstand -.6; N:porthole -.9; "
            "rug .1 .1 1.5x1.0; S:towel_rail -.4 .8; E bath_stool -1.25; lantern .3 0; "
        ),
        "Wheelhouse": (
            "@ ship_helm 1.0 -1.9 a-90; E chart_table 1.4; W bookshelf -2.7; W desk 1.1; @ office_chair -.75 1.1 a-100; W:star_chart 1.15 1.2; "
            "S half_cabinet -.9; S:ship_wheel -.9; S globe .9; N low_bookcase 0; W:ship_bell .25; W:lamp 2.15; N:lamp -1.2; lantern .1 -1.9; lantern .1 1.7; "
            "rug .1 -1.6 2.2x2.2; rug .2 1.7 2.0x1.8; S:porthole .7; E:life_ring 3.2; "
        ),
    },
    "submarine": {
        "LivingRoom": (
            "E sonar_console -1.1; N chart_table 2.75; N:gauges -.25; N filing_cabinet -.25; @ periscope .75 -.55; "
            "@ ship_helm -1.05 -.1 a180; S blanket_chest 2.3; @ coffee_table 1.9 1.3; rug 1.6 1.2 2.6x1.9; rug .75 -.55 1.7x1.7; "
            "E half_cabinet 2.2; E:porthole 2.2; E:lamp -.03; lantern .3 .9; lantern 1.9 -1.3; N:pipes .1 1.9; "
        ),
        "Hallway": (
            "N:pipes -4.7 2.6; N:pipes -.3 2.8; S:pipes 4.7 2.6; N console_table -4.7; N:mirror -4.7; S settle -3.4; S:porthole -4.0; S:porthole -2.8; "
            "N herring_barrel 7.9; N low_bookcase 3.7; N:picture1 3.7 .9x.55; S blanket_chest 4.4; S:life_ring 4.4; S filing_cabinet 8.1; W side_table .3; "
            "N:lamp -5.6; N:lamp .9; N:lamp 4.75; S:lamp -5.3; rug -3.4 .15 3.0x1.0; rug 3.9 .1 2.4x1.0; washing -1.9 0 1.6; "
        ),
        "EngineRoom": (
            "E ship_engine -.6; N ship_engine 1.2; S workbench 1.75; S:pegboard 1.75 1.4; W half_cabinet -1.55; W:gauges -1.55; W herring_barrel 1.6; "
            "S washer -1.6; lantern -.9 0; lantern 1.2 .7; washing -.9 1.1 2.2; rug -1.0 -.1 1.8x1.4; @ stool .55 .75; N:pipes 1.3 2.6; E:lamp 1.0; S:lamp -1.1; "
        ),
        "TorpedoRoom": (
            "E torpedo_tube -1.1; S torpedo_rack .45; W half_cabinet -1.2; W:gauges -1.2; N nightstand -1.2; N low_bookcase 1.15; N:life_ring 1.15; "
            "lantern -.1 -.4; rug -.2 -.2 1.5x2.0; S:pipes .3 2.4; N:lamp -1.45; S:lamp -1.4; "
        ),
        "Kitchen": (
            "N kitchen_counter -1.9; N stove -1.0; N hood -1.0 y1.5; N kitchen_counter -.1; N fridge .85; N kitchen_counter 1.85; S half_cabinet 1.35; S:picture3 1.35 .9x.55; "
            "S side_table -1.6; S:pipes 1.4 1.7; lantern .2 .1; rug .2 .1 1.9x1.2; W:lamp .9; S:lamp -1.1; "
        ),
        "PickleRoom": (
            "N pickle_vat -1.2; N pickle_vat -.1; N:lamp .75; W half_cabinet .3; W:gauges .3; E nightstand -1.0; S side_table 1.1; "
            "lantern -.1 .1; rug 0 .35 1.3x1.0; N:pipes 0 2.8; "
        ),
        "Bathroom": (
            "N bathtub -.85; E bathroom_sink .45; E:mirror .45; E toilet -.75; S nightstand 1.25; S:towel_rail 1.2 .8; W bath_stool 1.0; S:lamp -1.2; lantern .1 .1; "
            "rug 0 .25 1.4x.9; W:porthole -1.0; "
        ),
        "Lookout": (
            "E half_cabinet -1.75; E:ship_wheel -1.75; S desk .95; S:star_chart .95 1.2; S globe -1.15; "
            "rug .7 -.1 1.3x2.2; lantern .6 -.9; lantern .8 1.2; E:lamp -.6; N:lamp -.9; E nightstand .3; "
        ),
        "Bedroom": (
            "N bed -.75; N nightstand .55; N:porthole -.75; E wardrobe -2.2; S dresser -.95; S:mirror -.95; W low_bookcase .1; W:picture2 .1 .8x.55; "
            "rug .3 .9 1.7x2.0; lantern .5 .9; W:lamp -.75; E blanket_chest 1.6; E:life_ring 1.6; N:lamp .35; "
        ),
    },
}
