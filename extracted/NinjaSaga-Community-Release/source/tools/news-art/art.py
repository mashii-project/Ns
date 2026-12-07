# Extracts the game art the news covers and Event Menu banners are made of, into
# tools/news-art/art/<name>.png (kept; delete a file to extract it again):
#   python tools/news-art/art.py
# Then: node tools/news-art/covers.mjs
import os, sys
import swfart

here = os.path.dirname(os.path.abspath(__file__))
SWF = os.path.join(here, '..', '..', 'client', 'build', 'cdn', 'swf', '3.3.00810', 'swf')
OUT = os.path.join(here, 'art')

def ene(n, zoom=2):
    return ('sprite', f'enemies/ene_{n}.swf', f'Ene_{n}', zoom)

def panel_sprite(swf, cid, zoom=2):
    return ('sprite', f'panels/{swf}.swf', f'#{cid}', zoom)

def ns_bg(mission):
    return ('sprite', os.path.join(here, '..', '..', 'client', 'gj', 'ns', 'bg', mission + '.swf'), '#3', 2)

def img(swf, cid):
    return ('image', f'{swf}.swf', cid, None)

ART = {
    # villains and heroes (frame 1 of the battle clip)
    'pumpkin_king': ene(20101, 3), 'godzilla': ene(20093), 'taotie': ene(20127), 'hades': ene(20109),
    'poseidon': ene(20071), 'boss_begal': ene(20053, 3), 'turkey_champ': ene(20115), 'dark_santa': ene(20077, 3),
    'xmas_ape_king': ene(20042), 'frozen_skeleton': ene(20131, 3), 'ebisu': ene(20119), 'fukurokuju': ene(20121),
    'choco_commander': ene(20046, 3), 'choco_thief': ene(20045, 3),
    'skeleton_ninja': ene(20104, 3), 'zombie_samurai': ene(20105, 3),
    'furious_zombie': ene(534, 3), 'white_werewolf': ene(535), 'captain_skeleton': ene(536, 3),
    'golden_joker': ene(537, 3), 'geisha_ghost': ene(538, 3),
    'odin': ene(400), 'huginn': ene(401, 3), 'muninn': ene(402, 3),
    'rabbit_samurai': ene(508, 3), 'rabbit_fighter': ene(509, 3),
    'hachibi_father': ene(200), 'kyubi_father': ene(210),
    'tengu_goblin': ene(571, 3), 'blossom_spirit': ene(531, 3), 'sunflower_monster': ene(532, 3),
    # Ninja Sage's own season bosses (gamedata ns/events.json)
    'yuki_warrior': ene(20116, 3), 'snow_spirit': ene(20117, 3), 'yuki_onna': ene(20118, 3),
    'yang_dragon': ene(20099), 'yin_tiger': ene(20100), 'ahool': ene(20097), 'leak': ene(20096),
    'lembuswana': ene(20094), 'queen_hearts': ene(20085, 3), 'diamond_knight': ene(20084, 3), 'spade_knight': ene(20081, 3),
    'rodan': ene(20091), 'mothra': ene(20092),
    # Ninja Sage's Easter 2025, Anniversary 2025 and World Master Games 2025 bosses
    'kirin': ene(518), 'azure_dragon': ene(514), 'white_tiger': ene(516), 'vermilion_bird': ene(515), 'black_turtle': ene(517),
    'taikoman': ene(431), 'benzaiten': ene(20125), 'daikokuten': ene(20120),
    'master_titan': ene(20089), 'wrestling_gorilla': ene(20088), 'abbys_leviathan': ene(20087),
    'ghost_spectre': ene(20134),
    # 3.3's own Kyunoki (Phantom Kyunoki: head and both hands)
    'kyunoki_head': ene(256), 'kyunoki_left': ene(257), 'kyunoki_right': ene(258),
    # the whole Phantom Kyunoki (head and both hands together), Ninja Sage's menu drawing
    'kyunoki_full': ('sprite', os.path.join(here, '..', '..', 'client', 'gj', 'ns', 'PhantomKyunokiMenu.swf'), '#148', 2),
    # panel drawings
    'wishing_tree': panel_sprite('Panel_Sixth_Anniversary_2015_wishing_tree', 293, 3),
    'kage_a': panel_sprite('kage_menu', 306, 2), 'kage_b': panel_sprite('kage_menu', 315, 2),
    'fox_nine': panel_sprite('popup_tail_pet', 615, 3), 'fox_rainbow': panel_sprite('popup_tail_pet', 563, 3),
    'fox_ink': panel_sprite('popup_tail_pet', 513, 3),
    'coin_token': panel_sprite('shop_new', 321, 8), 'coin_gold': panel_sprite('shop_new', 329, 8),
    # pictures
    'iron_ninja': img('panels/Popup_IronManPackage_2019_Menu', 62),
    'odin_art': img('panels/Popup_FatherDay_Event_2015_Menu', 219),
    'tree_monster': img('panels/Halloween_2016', 224),
    'hooded_ghost': img('panels/Halloween_2016', 1),
    'golden_ball': img('panels/SoccerFever_2018', 16),
    'striker_wolf': ('sprite', 'pets/pet_227.swf', 'StaticFullBody', 3),   # Soccer Fever's Pet Package
    'ninja_girl': img('panels/arena', 533), 'ninja_samurai': img('panels/arena', 536),
    'bg_halloween_arena': img('panels/childrenday_mainmenu_2018', 8),
    'bg_halloween_street': img('mission/mission_284', 288),
    'bg_festival_night': img('panels/Popup_fatherday_2017_menu', 52),
    'bg_volcano': img('panels/limited_package_store_2018', 100),
    'bg_space': img('panels/Popup_Gauntlet_menu', 46),
    'bg_fire': img('panels/popup_tail_pet', 667),
    'bg_elements': img('panels/popup_tail_pet', 626),
    'bg_lake': img('panels/hunting_house2', 13),
    'bg_desert': img('panels/hunting_house2', 10),
    'bg_dojo': img('panels/hunting_house2', 1),
    'bg_torii': img('panels/hunting_house2', 22),
    'bg_hunting': img('panels/hunting_house2', 37),
    'bg_easter': img('panels/Popup_FatherDay_Event_2015_Menu', 2),
    'bg_heaven': img('panels/Popup_FatherDay_Event_2015_Menu', 1),
    'bg_kage_hall': img('panels/Popup_FatherDay_Event_2015_Menu', 3),
    'bg_village': img('panels/kage_menu', 176),
    'bg_arena': img('panels/arena', 541),
    'bg_ice': img('mission/mission_277', 241),
    'bg_cave': img('mission/mission_277', 121),
    'bg_stadium': img('panels/SoccerFever_2018', 354),
    'bg_candy': img('panels/Panel_ValentinesDay_2016_Menu', 93),
    'bg_sakura': img('panels/Popup_Sakura_Event_2016_Menu', 176),
    'bg_snow_village': img('panels/genzu_chronicles', 44),
    'bg_sunburst': img('panels/3rd_ann_menu', 27),
    'bg_night_sky': img('mission/mission_211', 78),
    # Ninja Sage's battle backgrounds of the season events (tools/client-build/ns-panels.mjs BGS)
    'bg_ns_easter': ns_bg('mission_1054'), 'bg_ns_anniversary': ns_bg('mission_1047'), 'bg_ns_wmg': ns_bg('mission_1055'),
    'bg_ns_ramadhan': ns_bg('mission_1049'),
    # the free Ninja Emblem trial's own pictures (the shell's TrialEmblemPanel, sprite 1243), for the promo
    'emblem': ('sprite', os.path.join(here, '..', '..', 'client', 'source', '3.3.00810', 'ninja_saga.swf'), '#1220', 10),
    'stopwatch': ('sprite', os.path.join(here, '..', '..', 'client', 'source', '3.3.00810', 'ninja_saga.swf'), '#1222', 7),
}

# pictures drawn on white: keep the round object only
ROUND = {'golden_ball'}

if __name__ == '__main__':
    only = set(sys.argv[1:])
    os.makedirs(OUT, exist_ok=True)
    for name, (kind, swf, sel, zoom) in ART.items():
        out = os.path.join(OUT, name + '.png')
        if (only and name not in only) or (not only and os.path.exists(out)):
            continue
        path = os.path.join(SWF, swf)
        try:
            size = swfart.sprite(path, sel, out, zoom) if kind == 'sprite' else swfart.image(path, sel, out)
            if name in ROUND:
                swfart.round_cut(out)
            print(name, size, flush=True)
        except Exception as e:
            print(name, 'FAILED', e, flush=True)
