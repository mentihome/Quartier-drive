#!/usr/bin/env bash
set -euo pipefail
sha256sum --check tools/characters/cast.sha256
logs=$(mktemp -d)
echo "Godot logs $logs"
check_game() {
    local name=$1
    shift
    XDG_DATA_HOME=$(mktemp -d) timeout 200 "${GODOT:-godot}" --headless --path game "$@" 2>&1 | tee "$logs/$name.log"
    if grep -E 'SCRIPT ERROR|ERROR:|Assertion failed' "$logs/$name.log"; then exit 1; fi
}
check_game import --editor --import --quit
check_game start --quit-after 120
check_game crowd_detail --fixed-fps 30 -s tests/crowd_detail.gd --quit-after 400
grep -q "CROWD DETAIL PASS" "$logs/crowd_detail.log"
check_game pocket_blend -s tests/pocket_blend.gd --quit-after 30
grep -q "POCKET BLEND PASS" "$logs/pocket_blend.log"
check_game stride_phase -s tests/stride_phase.gd --quit-after 30
grep -q "STRIDE PHASE PASS" "$logs/stride_phase.log"
for test in save_integrity recovery quarter_sound grill_contact stride equipment cup_60 smoke story_registry story_film chapter_one summer route training derby derby_reel field_story characters eye_contact public_cast route_stats cast_quality lighting world_graphics world_corridor; do
    echo "Testing $test"
    check_game "$test" --fixed-fps 60 -s "tests/$test.gd"
done
grep -q "QUARTER SOUND PASS" "$logs/quarter_sound.log"
grep -q "LANDING TALK PASS" "$logs/world_corridor.log"
grep -q "WORLD CORRIDOR PASS" "$logs/world_corridor.log"
check_game garage_cup --fixed-fps 30 -s tests/garage_cup.gd --quit-after 1300
grep -q "GARAGE CUP PASS" "$logs/garage_cup.log"
check_game garden_view --fixed-fps 30 -s tests/garden_view.gd --quit-after 880
grep -q 'GARDEN CAMERA PASS' "$logs/garden_view.log"
check_game conversation --fixed-fps 15 -s tests/conversation.gd --quit-after 1200
grep -q "CONVERSATION PASS" "$logs/conversation.log"
check_game dialogue_reel --fixed-fps 15 -s tests/dialogue_reel.gd --quit-after 1200
grep -q "DIALOGUE REEL PASS" "$logs/dialogue_reel.log"
check_game local_speech --max-fps 60 -s tests/local_speech.gd --quit-after 10000
grep -q "LOCAL SPEECH PASS" "$logs/local_speech.log"
check_game world_fonts --fixed-fps 15 -s tests/world_fonts.gd --quit-after 240
grep -q "WORLD FONTS PASS" "$logs/world_fonts.log"
check_game microphone --fixed-fps 15 -s tests/microphone.gd --quit-after 1800
grep -q "MICROPHONE PASS" "$logs/microphone.log"
check_game finale --fixed-fps 15 -s tests/finale.gd --quit-after 1200
grep -q "M27 FINALE PASS" "$logs/finale.log"
echo "Testing campaign_walk"
check_game campaign_walk --fixed-fps 15 -s tests/campaign_walk.gd
grep -q "C16 FREE PLAY PASS" "$logs/campaign_walk.log"
grep -q "TOUCH SLALOM PASS" "$logs/campaign_walk.log"
echo "Testing derby_roles"
check_game derby_roles --fixed-fps 15 -s tests/derby_roles.gd
# At twice the replay physics rate, C04 can return between two physics ticks.
check_game derby_handoff --fixed-fps 30 -s tests/derby_reel.gd --quit-after 3900
grep -q 'DERBY REEL PASS' "$logs/derby_handoff.log"
check_game friendly_result --fixed-fps 15 -s tests/friendly_result.gd --quit-after 12000
grep -q 'FRIENDLY PASS' "$logs/friendly_result.log"
echo "Testing placement path"
check_game placement --fixed-fps 15 -s tests/campaign_walk.gd -- --placement
grep -q "C16 FREE PLAY PASS" "$logs/placement.log"
for post in gate line; do
    check_game "night_$post" --fixed-fps 30 -s tests/night_watch.gd --quit-after 2800 -- "--$post"
    grep -q "N02 PASS $post" "$logs/night_$post.log"
done
check_game garage_report --fixed-fps 30 -s tests/garage_report.gd --quit-after 1400
grep -q 'GARAGE REPORT PASS' "$logs/garage_report.log"
echo "Testing tournament"
check_game cup_reel --fixed-fps 15 -s tests/cup_reel.gd
check_game cup_recovery --fixed-fps 15 -s tests/cup_recovery.gd
echo "Testing the festival opening, missing till, evidence and both council outcomes"
check_game festival_story --fixed-fps 15 -s tests/festival_story.gd --quit-after 3200
grep -q 'FESTIVAL STORY PASS' "$logs/festival_story.log"
echo "Testing setlist and C08"
check_game setlist --fixed-fps 15 -s tests/setlist.gd
check_game stage_reel --fixed-fps 15 -s tests/stage_reel.gd
check_game stage_steps --fixed-fps 30 -s tests/stage_steps.gd --quit-after 3700 -- --all-roles
grep -q "STEPS PASS" "$logs/stage_steps.log"
echo "Testing M10 choices, grill service, cancellation and receipts"
check_game grill_choices --fixed-fps 15 -s tests/grill_choices.gd
check_game grill_reel --fixed-fps 15 -s tests/grill_reel.gd
echo "Testing the title menu, two isolated tour modes, cancellation and return"
check_game menu_flow --fixed-fps 15 -s tests/menu_flow.gd --quit-after 620
grep -q 'SAVE SLOTS PASS' "$logs/menu_flow.log"
# A separate process must recover the actual slot and its backup.
exit_home=$(mktemp -d)
mkdir -p "$exit_home/godot/app_userdata/NEIGHBORS"
touch "$exit_home/godot/app_userdata/NEIGHBORS/exit-test"
for phase in start reopen; do
    log="$logs/exit-$phase.log"
    XDG_DATA_HOME="$exit_home" timeout 70 "${GODOT:-godot}" --headless --path game \
        --fixed-fps 15 -s tests/exit_flow.gd --quit-after 1200 -- "--$phase" 2>&1 | tee "$log"
    if grep -Eq 'SCRIPT ERROR|ERROR:|Assertion failed' "$log"; then exit 1; fi
    grep -q 'EXIT PASS' "$log"
done
grep -q 'EXIT FAILURE RECOVERY PASS' "$logs/exit-start.log"
grep -q 'EXIT COLD PASS' "$logs/exit-reopen.log"
# The second process must see the first process's per-role daily reward.
for phase in first reopen repair follow team; do
    script=greetings
    if [[ "$phase" = first || "$phase" = follow || "$phase" = team ]]; then
        greet_home=$(mktemp -d)
        mkdir -p "$greet_home/godot/app_userdata/NEIGHBORS"
        touch "$greet_home/godot/app_userdata/NEIGHBORS/greet-test"
    fi
    if [[ "$phase" = team ]]; then script=team_tip; fi
    log="$logs/greet-$phase.log"
    XDG_DATA_HOME="$greet_home" timeout 180 "${GODOT:-godot}" --headless --path game \
        --fixed-fps 15 -s "tests/$script.gd" --quit-after 5600 -- "--$phase" 2>&1 | tee "$log"
    if grep -Eq 'SCRIPT ERROR|ERROR:|Assertion failed' "$log"; then exit 1; fi
done
grep -q 'GREETING PASS' "$logs/greet-first.log"
grep -q 'BONDS PASS' "$logs/greet-first.log"
grep -q 'GREETING COLD PASS' "$logs/greet-reopen.log"
grep -q 'GREETING DAY PASS' "$logs/greet-reopen.log"
grep -q 'TIP PASS' "$logs/greet-first.log"
grep -q 'DECLINE PASS' "$logs/greet-reopen.log"
grep -q 'REPAIR PASS' "$logs/greet-repair.log"
grep -q 'TEAM TIP PASS' "$logs/greet-team.log"
grep -q 'FOLLOW PASS' "$logs/greet-follow.log"
check_game approach_space --fixed-fps 15 -s tests/approach_space.gd --quit-after 1900
grep -q 'PERSONAL SPACE PASS' "$logs/approach_space.log"
check_game workshop_entry --fixed-fps 30 -s tests/workshop_entry.gd --quit-after 2500
grep -q "WORKSHOP PASS" "$logs/workshop_entry.log"
for hz in 15 30 60; do
    check_game "keeper_$hz" --fixed-fps "$hz" -s tests/keeper_contact.gd --quit-after 320 -- "$hz"
    grep -q "KEEPER PASS $hz " "$logs/keeper_$hz.log"
done
check_game shot_step --fixed-fps 30 -s tests/shot_step.gd --quit-after 960
grep -q 'SHOT STEP PASS' "$logs/shot_step.log"
check_game shot_feet --fixed-fps 60 -s tests/shot_feet.gd --quit-after 2600
grep -q 'SHOT FEET PASS' "$logs/shot_feet.log"
grep -q 'RECEPTION PASS' "$logs/shot_feet.log"
check_game close_control --fixed-fps 30 -s tests/close_control.gd --quit-after 780
grep -q 'CLOSE CONTROL PASS' "$logs/close_control.log"
check_game pass_preview --fixed-fps 30 -s tests/pass_preview.gd --quit-after 1050
grep -q 'PASS PREVIEW PASS' "$logs/pass_preview.log"
check_game wing_derby --fixed-fps 30 -s tests/wing_derby.gd --quit-after 960
grep -q 'WING DERBY PASS' "$logs/wing_derby.log"
check_game match_input --fixed-fps 15 -s tests/match_input.gd --quit-after 1900
grep -q 'SHOT INPUT PASS' "$logs/match_input.log"
grep -q 'TOUCH STEER PASS' "$logs/match_input.log"
grep -q 'ENERGY PASS' "$logs/match_input.log"
check_game obstacles --fixed-fps 30 -s tests/obstacles.gd --quit-after 3200 -- --tour-play --festival-zone
grep -q 'SOLIDS PASS' "$logs/obstacles.log"
check_game stage_saves --fixed-fps 30 -s tests/stage_saves.gd --quit-after 610
test "$(grep -c 'DRUM EXIT PASS' "$logs/stage_saves.log")" = 2
grep -q 'STAGE SAVES PASS' "$logs/stage_saves.log"
check_game garage_floor --fixed-fps 30 -s tests/garage_floor.gd --quit-after 1800
grep -q 'GARAGE FLOOR PASS' "$logs/garage_floor.log"
check_game garden_places --fixed-fps 30 -s tests/garden_places.gd --quit-after 1200
grep -q 'GARDEN ACTIONS PASS' "$logs/garden_places.log"
check_game watering_contact --fixed-fps 30 -s tests/watering_contact.gd --quit-after 2400
grep -q 'WATERING PASS' "$logs/watering_contact.log"
check_game hill_access --fixed-fps 30 -s tests/hill_access.gd --quit-after 4000 -- --tour-play --festival-zone
grep -q 'HILL ACCESS PASS' "$logs/hill_access.log"
check_game hill_save --fixed-fps 15 -s tests/obstacle_save.gd --quit-after 2400 -- --hill
grep -q 'OBSTACLE SAVE PASS' "$logs/hill_save.log"
check_game garden_access --fixed-fps 15 -s tests/garden_access.gd --quit-after 185 -- --tour-play --festival-zone
grep -q 'GARDEN ACCESS PASS' "$logs/garden_access.log"
check_game market_walk --fixed-fps 12 -s tests/market_walk.gd --quit-after 800 -- --tour-play --market-zone --tour-low
grep -q 'MARKET WALK PASS' "$logs/market_walk.log"
check_game market_access --fixed-fps 15 -s tests/market_access.gd --quit-after 5000 -- --tour-play --market-zone --tour-low
grep -q 'MARKET ACCESS PASS' "$logs/market_access.log"
# Some commands use the same disposable profile across multiple Godot processes.
orchard_home=$(mktemp -d)
mkdir -p "$orchard_home/godot/app_userdata/NEIGHBORS"
touch "$orchard_home/godot/app_userdata/NEIGHBORS/orchard-test"
for step in harvest market finish second restore; do
    log="$logs/orchard-$step.log"
    XDG_DATA_HOME="$orchard_home" timeout 160 "${GODOT:-godot}" --headless --path game \
        --fixed-fps 15 -s tests/orchard_sales.gd --quit-after 2500 -- "--$step" 2>&1 | tee "$log"
    if grep -Eq 'SCRIPT ERROR|ERROR:|Assertion failed|leaked at exit' "$log"; then exit 1; fi
    grep -q 'ORCHARD END' "$log"
done
grep -q 'HARVEST PASS' "$logs/orchard-harvest.log"
grep -q 'ORDER CANCEL PASS' "$logs/orchard-market.log"
grep -q 'MARKET ROLLBACK PASS' "$logs/orchard-market.log"
grep -q 'MARKET FIRST PASS' "$logs/orchard-market.log"
grep -q 'MARKET LAST PASS' "$logs/orchard-finish.log"
grep -q 'SECOND GARDEN PASS' "$logs/orchard-second.log"
grep -q 'ORCHARD RESTORE PASS' "$logs/orchard-restore.log"
check_game estate --fixed-fps 30 -s tests/estate.gd --quit-after 120
grep -q "ESTATE PASS" "$logs/estate.log"
# A separate campaign profile for traffic and one for the interrupted wash.
for phase in traffic first finish check second restore; do
    if [[ "$phase" == traffic || "$phase" == first ]]; then
        wash_home=$(mktemp -d)
        mkdir -p "$wash_home/godot/app_userdata/NEIGHBORS"
        touch "$wash_home/godot/app_userdata/NEIGHBORS/ice-test"
    fi
    task=wash_walk
    marker="CAR WASH PASS $phase"
    if [[ "$phase" == traffic ]]; then
        task=wash_traffic
        marker="WASH TRAFFIC PASS"
    fi
    log="$logs/wash-$phase.log"
    XDG_DATA_HOME="$wash_home" WASH_STAGE="$phase" timeout 160 "${GODOT:-godot}" --headless --path game \
        --fixed-fps 15 -s "tests/$task.gd" --quit-after 1600 2>&1 | tee "$log"
    if grep -Eq 'SCRIPT ERROR|ERROR:|Assertion failed|leaked at exit' "$log"; then exit 1; fi
    grep -q "$marker" "$log"
done
# One household, interrupted drying and delivery, then a rainy second home.
for phase in rigs accept hang dry return restore second verify; do
    if [[ "$phase" == rigs || "$phase" == accept ]]; then
        linen_home=$(mktemp -d)
        mkdir -p "$linen_home/godot/app_userdata/NEIGHBORS"
        touch "$linen_home/godot/app_userdata/NEIGHBORS/ice-test"
    fi
    log="$logs/linen-$phase.log"
    XDG_DATA_HOME="$linen_home" LINEN_STAGE="$phase" timeout 160 "${GODOT:-godot}" --headless --path game \
        --fixed-fps 15 -s tests/linen_round.gd --quit-after 3500 2>&1 | tee "$log"
    if grep -Eq 'SCRIPT ERROR|ERROR:|Assertion failed|leaked at exit' "$log"; then exit 1; fi
    grep -q "LINEN PASS $phase" "$log"
done
# Cart journey, interrupted handoff, second role and next business day.
ice_home=$(mktemp -d)
mkdir -p "$ice_home/godot/app_userdata/NEIGHBORS"
touch "$ice_home/godot/app_userdata/NEIGHBORS/ice-test"
for stage in home market sell check; do
    log="$logs/ice-$stage.log"
    XDG_DATA_HOME="$ice_home" ICE_STAGE="$stage" timeout 160 "${GODOT:-godot}" --headless --path game \
        --fixed-fps 15 -s tests/ice_walk.gd --quit-after 3050 2>&1 | tee "$log"
    if grep -Eq 'SCRIPT ERROR|ERROR:|Assertion failed|leaked at exit' "$log"; then exit 1; fi
    grep -q "ICE PASS $stage" "$log"
    if [ "$stage" = sell ]; then
        # Keep the shop route independent of the two festival playthroughs.
        for branch in champion placement; do
            story_home=$(mktemp -d)
            profile="godot/app_userdata/NEIGHBORS"
            mkdir -p "$story_home/$profile"
            touch "$story_home/$profile/ice-test"
            receipt=summer_v2.json
            # The backup after sale three still owns one paid-for portion.
            if [ "$branch" = placement ]; then receipt=summer_v2.json.bak; fi
            cp "$ice_home/$profile/$receipt" "$story_home/$profile/summer_v2.json"
            story_log="$logs/market-$branch.log"
            XDG_DATA_HOME="$story_home" timeout 290 "${GODOT:-godot}" --headless --path game \
                --fixed-fps 15 -s tests/market_story.gd --quit-after 24500 -- "--$branch" 2>&1 | tee "$story_log"
            if grep -Eq 'SCRIPT ERROR|ERROR:|Assertion failed|leaked at exit' "$story_log"; then exit 1; fi
            grep -q "M16 FESTIVAL CONE PASS" "$story_log"
            grep -q "M01-M27 PLAYTHROUGH PASS · 27 single payouts · $branch" "$story_log"
            grep -q "MARKET STORY PASS" "$story_log"
        done
    fi
done
grep -q 'TRAVEL PASS' "$logs/ice-market.log"
grep -q 'ICE ROLLBACK PASS' "$logs/ice-market.log"
grep -q 'ICE CANCEL PASS' "$logs/ice-market.log"
# Play the second day from a copy so the shop test starts from the same receipt.
restock=$(mktemp -d)
profile="godot/app_userdata/NEIGHBORS"
mkdir -p "$restock/$profile"
touch "$restock/$profile/ice-test"
cp "$ice_home/$profile/summer_v2.json" "$restock/$profile/summer_v2.json"
XDG_DATA_HOME="$restock" ICE_STAGE=repeat timeout 120 "${GODOT:-godot}" --headless --path game \
    --fixed-fps 15 -s tests/ice_walk.gd --quit-after 1400 2>&1 | tee "$logs/ice-repeat.log"
if grep -Eq 'SCRIPT ERROR|ERROR:|Assertion failed|leaked at exit' "$logs/ice-repeat.log"; then exit 1; fi
grep -q "ROTATING MENU PASS" "$logs/ice-repeat.log"
# Use the same market earnings to test interrupted purchases and a cold load.
for stage in shop owned; do
    log="$logs/shop-$stage.log"
    XDG_DATA_HOME="$ice_home" ICE_STAGE="$stage" timeout 120 "${GODOT:-godot}" --headless --path game \
        --fixed-fps 15 -s tests/shop_retry.gd --quit-after 1750 2>&1 | tee "$log"
    if grep -Eq 'SCRIPT ERROR|ERROR:|Assertion failed|leaked at exit' "$log"; then exit 1; fi
done
grep -q 'SHOP RETRY PASS' "$logs/shop-shop.log"
grep -q 'SHOP RESTART PASS' "$logs/shop-owned.log"
# One garden visit over three processes. The profile belongs to this test.
care_home=$(mktemp -d)
mkdir -p "$care_home/godot/app_userdata/NEIGHBORS"
touch "$care_home/godot/app_userdata/NEIGHBORS/care-test"
for stage in offer resume check; do
    log="$logs/care-$stage.log"
    XDG_DATA_HOME="$care_home" timeout 160 "${GODOT:-godot}" --headless --path game \
        --fixed-fps 15 -s tests/lawn_help.gd --quit-after 3800 -- "--$stage" 2>&1 | tee "$log"
    if grep -Eq 'SCRIPT ERROR|ERROR:|Assertion failed|leaked at exit' "$log"; then exit 1; fi
    grep -q 'CARE END' "$log"
done
grep -q 'FROM GREETING TO MARKET PASS' "$logs/care-offer.log"
grep -q 'LAWN REQUEST PASS' "$logs/care-offer.log"
grep -q 'CARE PARTIAL PASS' "$logs/care-offer.log"
grep -q 'LAST STRIP ROLLBACK PASS' "$logs/care-resume.log"
grep -q 'CARE FINISH PASS' "$logs/care-resume.log"
grep -q 'CARE REGROWTH PASS' "$logs/care-check.log"
# Independent leaf help. Restart after a partial sweep and a simulated failed write.
leaf_home=$(mktemp -d)
mkdir -p "$leaf_home/godot/app_userdata/NEIGHBORS"
touch "$leaf_home/godot/app_userdata/NEIGHBORS/ice-test"
for stage in start retry finish check; do
    log="$logs/leaves-$stage.log"
    XDG_DATA_HOME="$leaf_home" LEAF_STAGE="$stage" timeout 120 "${GODOT:-godot}" --headless --path game \
        --fixed-fps 15 -s tests/leaf_walk.gd --quit-after 1200 2>&1 | tee "$log"
    if grep -Eq 'SCRIPT ERROR|ERROR:|Assertion failed|leaked at exit' "$log"; then exit 1; fi
    grep -q "LEAF PASS $stage" "$log"
done
diff <(sed -n 's/^PARTIAL //p' "$logs/leaves-start.log") <(sed -n 's/^RESTORED //p' "$logs/leaves-finish.log")
check_game obstacle_save --fixed-fps 15 -s tests/obstacle_save.gd --quit-after 2200
grep -q 'OBSTACLE SAVE PASS' "$logs/obstacle_save.log"
check_game compact_hud --fixed-fps 15 -s tests/compact_hud.gd --quit-after 1350
grep -q 'COMPACT HUD PASS' "$logs/compact_hud.log"
check_game festival_zone --fixed-fps 60 -s tests/festival_zone.gd --quit-after 800 -- --tour-play --festival-zone
grep -q 'FESTIVAL ZONE PASS' "$logs/festival_zone.log"
check_game tour_modes --fixed-fps 15 -s tests/tour_modes.gd
grep -q 'TOUR MENU PASS' "$logs/tour_modes.log"
echo "Checking the full resident visit to both stages from the neighbourhood path"
# chair_landing extends stage_visit and keeps the full M12 route and dialogue.
check_game stage_visit --fixed-fps 30 -s tests/chair_landing.gd --quit-after 4200
test "$(grep -c 'CHAIR LANDING PASS' "$logs/stage_visit.log")" = 2
grep -q 'STAGE VISIT PASS' "$logs/stage_visit.log"
check_game chair_wheels --fixed-fps 24 -s tests/chair_wheels.gd --quit-after 160
grep -q 'WHEELS PASS' "$logs/chair_wheels.log"
echo "Testing foot contact, carrying and wheelchair movement on the ramp"
check_game footing --fixed-fps 30 -s "$PWD/tools/characters/check_stride.gd" --quit-after 1400
grep -q 'STRIDE PASS' "$logs/footing.log"
echo "Testing crate pickup, walking, grip, release and low-preset contact shadows"
check_game crate --fixed-fps 15 -s tests/crate_contact.gd --quit-after 620
grep -q 'CRATE PASS' "$logs/crate.log"
for role in 0 1 2 3 4 5; do
    check_game "crate_close_$role" --fixed-fps 15 -s tests/crate_contact.gd --quit-after 620 -- --close "--role=$role"
    grep -q 'CRATE PASS' "$logs/crate_close_$role.log"
done
check_game crate_quarter_turn --fixed-fps 15 -s tests/crate_contact.gd --quit-after 620 -- --close --across --role=3
grep -q 'CRATE PASS' "$logs/crate_quarter_turn.log"
check_game crate_dense --fixed-fps 60 -s tests/crate_contact.gd --quit-after 920 -- --close --role=3 --dense
grep -q 'CRATE PASS' "$logs/crate_dense.log"
check_game crate_release --fixed-fps 60 -s tests/crate_contact.gd --quit-after 920 -- --close --role=1 --dense
grep -q 'CRATE PASS' "$logs/crate_release.log"
check_game crate_dense_across --fixed-fps 60 -s tests/crate_contact.gd --quit-after 920 -- --close --across --role=3 --dense
grep -q 'CRATE PASS' "$logs/crate_dense_across.log"
check_game crate_dense_role5 --fixed-fps 60 -s tests/crate_contact.gd --quit-after 920 -- --close --across --role=5 --dense
grep -q 'CRATE PASS' "$logs/crate_dense_role5.log"
check_game crate_far_across --fixed-fps 60 -s tests/crate_contact.gd --quit-after 920 -- --across --role=3 --dense
grep -q 'CRATE PASS' "$logs/crate_far_across.log"
echo "Testing all six grill poses on one kettle, cancelling, approaching and returning to a portable bowl"
check_game kettle --fixed-fps 15 -s tests/free_grill.gd --quit-after 1800
grep -q 'FREE GRILL PASS' "$logs/kettle.log"
echo "Testing crate alignment, obstruction, cancellation and quarter turns"
check_game crate_approach --fixed-fps 30 -s tests/crate_approach.gd --quit-after 1350
grep -q 'CRATE APPROACH PASS' "$logs/crate_approach.log"
check_game crate_angled --fixed-fps 15 -s tests/crate_contact.gd --quit-after 620 -- --angled
grep -q 'CRATE PASS' "$logs/crate_angled.log"
