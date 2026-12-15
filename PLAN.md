# Planning

* Reminders
    * [https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_styleguide.html]
    * Feature branch development style with PR's back to main

* Action steps
    * Vector normalization problems
        * get warnings a lot, sometimes while placing towers
        * look into how to find where in gdscript C++ warnings from the godot engine are coming from
            * spam of 800 warnings a second
            * debug level, place pepper towers to box in enemies quickly
            * mentor to investigate what we can do here
        * for this case, may need something more c++ debugger (!!) in order to track things down
            * some googling suggests this may be the case
            * not convinced yet that godot native debugger can't help, though, haven't tried it yet
        * running the project
            * noted that there are a number of warnings about shadowing - should probably clean those up
            * noted that if we run the project w/o starting from editor, we don't get the current wave thing - we get empty grid?
            * noted that I don't see any of the slow spin guys (at least, not that I saw) - bug?
            * am able to repro this maybe 50% of the time.
                * only happens I believe while enemies are on screen.
                * happens even if not moving placeable towers around.
                * based on timing spacing, looks like it may be happening every frame once it happens - 0.016 sec deltas, ish, would be 60fps
            * tried hopping to github code for source (!!)
                * can do this via right-click, go to github source
                * poked around a bit and found core/math/math_funcs.h which defines is_finite to be !is_nan and !is_inf
                * presumably this means that at least one of the components of some vector has become nan or inf
                * still not overly helpful without a gdscript trace to help find stuff
                    * however...I suspect this may mean that the error doesn't occur directly downstream of gdscript
                    * seems plausible that we're hitting this in response to rendering or physics processing or something
                    * may therefore not have a parent gdscript function to reference since there may not be any executing
            * gdb attempt...
                * there are no symbols for this godot build (ugh) - so I can't break by name...sigh...
                * ...additionally, there doesn't seem to be a clear way to get a godot with symbols - they want you to build to do that (!!) unless on android
                * very unsatisfying answer here, honestly -- clearly the PRINT_WARN has some amount of data in it since it shows where things happened
                * at this point, my best answer (ugh) is to maybe try debug printing various vectors each frame (!!) to see if we can find a problem
                    * but this is really kind of terrible -- would require instrumenting tons of places in the code.
                    * maybe alt: add asserts/warnings/errors to vectors at various points in the event that they're not finite -- still lots of manual work
                * possible alt idea: when we see these crop up, could break in godot debugger and examine live objects
                    * this is also horrible, because live objects may be lots, and who knows where (if anywhere!) to find the vector(s) in question
        * noted: soup towers do not seem to have this problem
            * sure enough, ran ~10 times with soup towers making a horizontal row, no issues
            * ran several times with pepper towers making a horizontal row, saw errors in many runs
            * suggestion: something in pepper tower math may be at fault - particularly, could have a div by 0 someplace if we're not covering all bases
            * code inspection: arc_coefficient could possibly end up with div by 0
            * added printerr for nan or otherwise non-finite arc_coefficient...
                * ...and that error prints a few times with pepper towers running. muahahahaha.
    * Possible slight detour: maps
        * May want to define a couple maps
        * blocked cells
        * unbuildable cells
        * entry and exit
        * tile image selection
        * in progress on this front
    * Discussion - revision control superpowers
        * don't be afraid to have multiple branches with commits on them, that's part of what branching is about.
        * especially with git, branches are so cheap/free/easy that they should be your go-to for experimenting with stuff, etc.
        * understood switching between working branches constantly can also be draining, but:
            * our project (at least) is small enough that you could literally clone it a second time into a "scratch" version and make one-off tiny branches there
            * alt: git stash can be helpful, although in some senses it may make more sense to get to a reasonble commit point and commit instead
    * Phase 4 work items:
        * currency
            * how do players gain this? defeating enemies? other?
                * should we consider payment-for-damage model? would allow softer fail perhaps?
            * where (in code) do we track this?
            * where (in ui) do we show this?
                * can we come up with something on-theme for this? Seasonings? Pots and Pans? Other?
            * how do towers properly deduct from this?
            * planning: how do we balance this? what stats do we need? feels like data is important before just diving in...
        * life
            * how much do players start with? map defined? constant?
            * where (in code) do we track this?
            * where (in ui) do we show this?
            * how do enemies properly deduct from this?
                * likely need a destination area -- enemies that get here unspawn but do life damage
    * Phase 5 work status:
        * Goal: 6-ish towers - adjust? keep?
        * Goal: 3-ish enemies - adjust? keep?
        * Goal: 2-ish maps
            * we don't have these yet
            * may need to plan some stuff out regarding map authoring
                * ex: blocked tiles
                * ex: forced open (unbuildable) tiles
                * ex: different start/end locations for enemies
        * grid pathing working
        * enemy waves working
        * input methods working
        * currency working
        * life working (end of game)
        * basic UI in place
            * intro/start UI?
            * level select UI?
            * about screen to list credits and such
        * is there anything missing from this list?
    * Phase 6 work status:
        * telemetry integrated
            * what do we track? damage? hp loss? enemy waves? seeds for waves? tower locs?
            * where do we track this? on device, but provide as log to submit? where/how? email?
            * can/should we set up enough to "replay" the game that the player did by replaying the log? or is that hard and/or overkill?
        * do we want to pause/prompt the player for info at points via the game, or just manually?
        * do we need a save system of some kind for progress, or is that not needed yet?
        * do we need metagame progression of any kind? permanent upgrades for towers, say?
        * do we need some kind of sound effects and/or music to be included?
            * thought: breakfast at tiffany's would be hilarious music, but probably also copyright violation
        * need to create a release of the game - web? windows? android?
            * if web, where do we host? but...does that allow for easy telemetry gathering?
        * what other remaining items/features do we need for playtesting?
    * Skills to try
        * debugging with the Godot debugger
            * need to research how this looks/works
            * stepping in/out/over
            * breakpoints
            * examining and changing values in memory
            * example: something isn't working the way one expects
            * example: breakpoints all over your new code to verify it is behaving
        * profiling with the Godot profiler
            * need to research how this looks/works
        * discussion of some topics from the programming guide book by Chris Zimmerman
            * should pick a few of these to talk over, possibly one per session, as design/coding meta instruction
    * Future segment of roadmap planning
        * save system?
        * different modes?
            * survival (waves increasing size/difficulty until dead)
            * restricted (some tower types disabled)
            * scored (points for "things" - defeating enemies, saving money, fewer towers, etc.)
            * campaign?
        * difficulty levels?
        * more maps?
        * more tower types?
            * consider effects in addition to different damage models
        * more enemy types?
            * consider things other than speed+health in the mix
        * meta progression?
            * permanent tower upgrades?
            * permanent enemy debuffs?
            * unlock new tower types?
        * more chocolatey enemy movement?
        * more chocolatey attack visuals?
        * consider mobile input models?
    * Future cleanups
        * get png and tres names to be more sensible - want them to link more obviously

* Roadmap
    * COMPLETE - Phase 1 - fixed tower, fixed enemy, verify tower attack works, enemies can be damaged
        * Initial map setup
            * add/remove of child scenes
            * possibly also instantiate
        * Initial tower setup
        * Initial mob setup
        * General object finding, interfaces, etc.
        * General organization in Godot
            * area 2d may be helpful
    * COMPLETE - Phase 2 - moving enemy, single, fixed tower, verify behaviors
        * Moving mob setup
            * Consider gridded approach and how path finding and path following work in such a model
        * Add second/nth fixed towers for additional testing
            * For parallel dev, maybe second type of tower while mob movement is in process
    * Phase 3 - player ability to place towers (zero cost, debug)
        * Initial UI setup
    * Phase 4 - currency and life
    * Phase 5 - any remaining items for minimum viable product
    * Phase 6 - plan for playtesting (tbd what items ultimately go here)

# Progress 2026-12-10

* Action steps
    * Exhibition discussion
        * Scheduled with both advisors for 1/14 from 1:40-2:20
        * Planning for this to be a combined exhibition since both working on a single project
        * Mentor expects to attend in person (woo!)
        * Any content/decisions/discussion we need to have to prep for that? Or premature?
            * will require mentor feedback for learning plans
        * Also worth noting: Can view nearly 100 commits (!!) on github for the project, which is _awesome_
        * DONE
    * Note regarding 11a meeting for mentor
        * Can reschedule that if we need to be reviewing at that point, but would be good to know if that's likely the case ahead
        * Given PR is ready, suggest 11 a.m. stop point anyway -- will be a lot of review if still going at that point!
        * DONE
    * Note regarding advisor attending 12/17 8:30a meeting (next week)
        * DONE
    * User Tower Placement
        * user placement of towers - UI to show options, pick what to place
            * suggest UI is in screen space; could possibly be child of camera so zoom doesn't apply, etc.
            * can also refactor this later if we decide to provide player-controlled zoom, positioning
        * user placement of towers - mouse input following
            * suggest basic movement to start, not worrying about snapping or path cells
        * user placement of towers - cell grid snapping
            * need this to work appropriately with player input -- getting the "feel" of this right may be tricky
            * suggest tracking cursor pos (raw) and tower pos (snapped) separately, and decide what snap is required for cursor pos
        * user placement of towers - allowed/disallowed cells
            * once snap operational, can allow/disallow cells (may happen auto from tower logic if we use move_to)
        * response to tower placement - repathing for enemies
            * poll of timestamp is reasonable first approach
            * do not worry about trying to optimize too much on this - do the simple/easy-to-understand thing first
        * PR is in place, so assume this is ready to go
        * additional post cr notes:
            * future: often include a Nil state for state machines -- indicate startup so can do xn-to-idle, etc. - not needed here I think, but future note
            * colors - may make sense to give those names - colorInvalid, colorValid - and use those as the self_modulate
            * await for is_tower_position_valid - still because complaints if not?
            * place_tower error - probably want to return in that case, not crash w/o gdscript for .new?
            * PLACING error - maybe set state back to idle in that case? otherwise eternally stuck in placing...
        * DONE

# Progress 2026-12-03

* Action steps
    * Check on advisor setup - significant disparity between the two?
        * expectation is everything is fine, would have heard if there were issues
        * advisors follow different schedules so this isn't an issue
    * historic note regarding UI: it's all plumbing, all the way down
        * typically getting UI to work reasonably ends up being a lot of hooking random-seeming things together
    * for some of this work, may be worth considering a formal state machine?
        * set of named/fixed states: Idle, Set Tower, Move Tower, Place Tower
        * update logic runs based on current state - helps separate per-state logic from general logic
        * user actions (or internal logic in states) causes transition from one state to another
            * typically define a "set state" function which is always called to cause a state change
        * can also encode special logic to occur on state edges (entry into state, exit from state)
            * much of this can go in the aforementioned "set state" function
        * state machines can also be of use to create more complex/interesting enemy behavior!
    * Review 3rd enemy type
        * bread loaf enemy has been created
        * DONE
    * Building additional enemy type while waiting for UI/placement work to be unblocked
        * seems reasonable approach
        * could also examine currency gain as well

# Progress 2026-11-19

* Action steps
    * Note regarding 1:30p second phase meeting (if that works with lunch)
        * mentor has 2p meeting
    * For this afternoon: project plan docs for signatures
        * probablay need to handle these for school stuff
        * DONE
    * Discussion regarding overriding Godot builtin methods
        * Sounds like this may actually be a somewhat risky proposition
        * [https://docs.godotengine.org/en/stable/tutorials/best_practices/godot_interfaces.html#accessing-data-or-logic-from-an-object]
        * We may experiment with this some if desired, but at present, it sounds better to avoid
    * Phase 2 tower work queue:
        * pepper tower - projectile - single target, fast, small damage, scattershot
        * need to do review on this PR
        * DONE
    * Consider Phase 2
        * are we done? If not, what is missing?
        * mentor view is that we've accomplished what we needed here and a bit over
        * if agreed, should tag appropriately once both PRs are merged and behavior is confirmed
        * AGREED: same as before, once both PRs are merged, mentor will add a tag to the repo
        * DONE: rm-phase-2

# Progress 2026-11-12

* Action steps
    * Phase 2 enemy work queue:
        * enemy variety - add second enemy type
            * fast low-health enemy
            * work on generalizing enemy class
            * started review on this; continue review on:
                * fast_enemy.gd.uid
                * fast_enemy.tscn
                * nav_grid.gd
                * test_enemy.tscn
            * DONE - reviewed and in
        * wave spawning - add some way to spawn waves of enemies
            * recall this will be where random seeds probably fit -- waves = the run, I think?
            * some work in process on waves, but not ready for PR yet
            * have an RNG class available for "ownership" model for this
            * DONE - reviewed and in
    * Phase 2 tower work queue:
        * Create second type of tower
            * fast small damage single target?
            * slow large damage single target?
            * slow large damage area-of-effect at projectile?
            * (plenty of other possibilities)
        * pepper tower - projectile - single target, fast, small damage, scattershot
        * need to do review on this PR
        * REVIEW IN PROGRESS - have projectile.gd remaining to review

# Progress 2026-11-05

* Action steps
    * finish review
        * should leave PR in state we're at
        * we're on test_enemy.gd for reference, looking at update_path and such
        * covers next three points
        * DONE
    * Consider solution for scaling everywhere
        * Possibility: scale camera (view) so factor is applied one place
        * Possibility: scale images (but has issues with mismatch to bodies, etc.)
        * Possibility: player controlled zoom (would likely require off-screen indicators for things)
        * discussed - work comingled with map work
        * DONE
    * Work on a basic map
        * should define entries and exits for mobs
        * also consider how maps add/remove
        * also consider map features - auto/start towers, say
        * work in progress on this front, comingled with zoom issues
        * DONE
    * How do we enforce tower-to-grid behavior?
        * presumably same grid as pathing for simplicity although not requirement if we have reason to diverge
        * consider grid coordinate system perhaps?
            * single mapping system (class? functions?) from grid coords to pixels
            * store/set tower pos in grid coords instead of pixels?
        * this is in progress and/or done with the map work
        * DONE
    * discuss pathing when things change
        * repath from cur to goal always possible
        * if nobody can be "sat atop of" then could also do nearest point to get segment
        * perhaps this is a reasonable point for a signal - on_path_cells_changed or similar
        * discussed - plan is to have mobs repath when needed from their current position
    * query: should we consider seeking interested parties to provide nicer art?
        * doing this would be side quest for programming I think
        * on the other hand, nicer art would provide a better experience - think playtesting
        * unclear if there are other students that may be interested in volunteering on this
        * is this worth pursuing, or should we leave this as is and not sweat it?
        * if we do this, we should also make crystal clear image formats and sizes and such
        * if we do this, should make clear our licensing and that it works for people
        * PROBABLY: do not pursue this idea much further
    * query: should we do anything about sound?
        * possible resource: https://en.wikipedia.org/wiki/Wikipedia:Free_sound_resources
        * definitely not something we should spend much time on...but again may help the experience - playtesting
        * another area of: should we open this to volunteer students? not sure if anyone is in this camp
        * if we use "found footage" here (resources linked above) will need to be very clear on licensing
            * ex: can/should we check in to our project, or link to theirs directly? will Godot do that?
            * ex: if we use their asset, does it impact our licensing?
        * may consider doing this - wait until closer to playtest
    * Evaluation docs
        * when should we sign these?
        * do we want to go through these together or individually?
        * probably should plan to do in the afternoon meeting - probably start 2p to make sure we have time
        * DONE - signed these in the afternoon session
    * Consider Phase 1
        * Once we have map, can set up "real" test of map + tower + mob and prove out these parts
        * Are we basically done?
        * Suggest we label/tag/whatever this in git for progress checking/history/etc.
            * Mentor to get this taken care of after current PR goes through
        * DONE - tag added to repository - rm-phase-1

# Progress 2026-10-29

* Action steps
    * constants.gd missing
        * should repair and PR into main
        * fixed
    * Continue work on grid-based pathing
        * Constraints on mobs
        * Constraints on towers
        * General algorithm
        * Path Following vs. Path Finding
        * reviewed and submitted - this is complete
    * Consider solution for scaling everywhere
        * discussed - work comingled with map work - in review
    * Work on a basic map
        * work in progress on this front, comingled with zoom issues - in review
    * How do we enforce tower-to-grid behavior?
        * this is in progress and/or done with the map work - in review
    * Discuss notion of driving towards a playtest
        * Is this something we'd like to do? Discuss focus tests in professional gamedev.
          * In agreement that this makes sense as goal #2
        * Sync or async? If sync, where/when/who? If async, how do we gate appropriately, and record?
          * async link seems less likely to work
          * sync on specific point test may be better
          * possibly playtest at robotics competitions
        * If we provide web version, could allow subset of students to try it out?
        * Telemetry? How do we record what they did, how they did it, etc.?
          * could do local instead of network as well

# Progress 2026-10-22

* Action steps
    * Notes regarding overall plan and daily action steps
        * Big one: Mentor trying to be ahead, so expect more actions than can fit in a day on purpose
    * Become familiar with the GDScript style guide
        * [https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_styleguide.html]
        * Expectation is that we'll all use this to organize/name things for consistency
    * Consider if there are additional refinements to the design that we need to discuss
        * Random ideas from mentor
            * perhaps with the kitchen/food idea: instead of losing life we gain pounds if something gets through
            * riffing on that idea, perhaps we could also add a way to lose pounds again - treadmill? doesn't quite fit the theme though
            * perhaps food goes either to compost or to be eaten - may form an interesting model for damge (can still be hp on mobs internally)
    * Optional consideration: pair programming
        * Mentor has not experience with this, but has heard good reports from others
    * Work on a basic enemy
        * once converted to 4.7.2 set up PR and do review
    * Work on a basic tower
        * use a direct call on an enemy to take damage
        * once ready set up PR and do review

# Progress 2026-10-15

* Groundwork
    * Meetings - start, end, others? Text comms, via what channel?
        * Teams meeting to start and end
        * Need to figure out a way to share screens
        * 2:30 p.m. meeting end of day
        * send text number for instant comms
        * Future: Create channel in Teams - can we invite guest?
    * Initial paperwork bits - orientation, planning checklist - do we have this from Tony?
        * Tabled until we have the documents from Tony
        * Got documents during day, went through in afternoon session
    * Alt: phone text for attention
        * done
    * Use of AI - suggest no; require human explain/review; who owns code?
        * plan: generally no, can do reviews
        * plan: notify and track if ai gen code is used
    * Software
        * Godot (should agree on version - suggest 4.7.2 as latest stable)
            * agreed on this aspect
        * Git (suggest install from git-scm.com - standard git)
            * already in place - may be different than standard client
        * Github accounts for each person - then notify davidm to add to project
            * plan is to use onion-td
            * AsherBean - add as contributor
            * BowedMars374878 - add as contributor

* Design discussion
    * Clarification on basics:
        * Players place towers, which auto-fire at enemies when they are in range
        * Enemies move toward some goal; arrival there has negative results for player
    * Grid path vs. follow shape vs. ? for mobs
        * vote is for path solving, probably gridded, for mobs, rather than fixed path
        * could have environmental obstacles that exist
        * towers produce blocked grid cells
        * terrain that can't be placed? terrain that costs more?
        * could also check only at wave start
    * Theme?
        * Not strictly required but can provide some useful guiderails for what kinds of things we’re doing
        * fantasy, ranged, melee, sci-fi, chemistry, school, etc.
        * dictionary pages for random words
        * goal: discuss at afternoon meeting
    * Target input methods? Mouse? Target platforms? Web? Windows?
        * Suggest mouse to start
        * May investigate fancy input mapping in Godot (need doc link)
        * web, moble, desktop in Godot
        * get it working on one platform - desktop and mouse - can extend later
    * Grid vs. shape vs. set spot vs. ? for towers
        * based on mobs doing gridded pathing, we think towers are free grid placement
        * based on mobs, may have environmental costs or blockages
    * Waves: Fixed? Random seeded? Other? Multiple modes?
        * budget of strength that increases as time goes on
            * randomize units inside that
            * give player some info beforehand to map strategy
            * balancing will be more challenging in this approach
            * could let player know what wave will look like before start
            * could also let them know next N waves
        * seeded random - could display seed and/or allow player to input
            * could provide interesting behavior for cross player competition
    * Loss condition: Health? Money? Other?
        * Life counter - enemies may have differing amounts of damage they do
    * Currency gain: kills, mining, set per level, other? Multiple?
        * killing enemies provides currency
            * approximately should consider scaling currency gain with life damage
            * doesn't have to strictly go that way - could have low damage, high health, high currency mob
        * could also be currency generator towers of some form
    * Upgrade towers or buy new ones or both?
        * Non-tower upgrades (global lift)?
        * table this discussion for future
    * Real-time tower purchase, pause between waves, both, other?
        * allow both - allow purchase between waves, but some during
        * hero system - during wave can run around and attack
    * Can mobs attack towers or just life?
        * towers not killable to start
        * not completely closing the door on this idea though
    * Physics for projectiles or direct damage numbers?
        * visual effect to indicate, but not physics behavior directly
        * may revisit physics idea later
    * Effects - slow, fast, reverse, others?
        * interesting, but upgrades/future things
        * small chance for critical, insta-kill
        * maybe teleport back further in the wave
    * Sound effects? Music? Graphics presentation?
        * Ideally _low_ time spent on these, since programming (and design) focused internship
        * But probably want to at least "sell" this a bit - and these aspects will 100% help
        * maybe some pixel art to start for sprites - but don't go crazy
    * What counts as our minimum viable product?
        * N towers? 2 long range, 2 short range, 2 support - 6-ish towers
        * M enemies? 1 fast weak, 1 generic, 1 slow strong - 3-ish enemies
        * P maps? 1 generic, 1 with obstacles - 2-ish maps
        * grid pathing working
        * input methods working
        * currency working
        * life working (end of game)
        * basic UI in place
    * Other aspects we should consider? What's not on this list?
    * Stretch goal? Playable hero for instant impact
    * Instant abilities for players

* Action steps
    * Consider ideas for theme for discussion in the afternoon
        * kitchen under attack by baked goods
        * other foods & utensils & pots & pans are the defenders
        * soup pot that splashes with soup - area damage
        * bread enemy - falls into multiple slices
        * toasted status, baking as something
        * fire damage
        * soaking/wet as an effect - slows them down
        * wet = less durable, damage multiplier effect
        * freezing could happen more effectively against soggy
    * Get everyone as a contributor to the github project
        * done
    * Work on a basic enemy
        * in progress on this - area2d + damage = done, but older version
        * do not use Godot signals here - the broadcast model doesn't make sense here
        * consider that indicating damage is a structure, not a number
    * Get basic main scene with subfolder nodes in place
        * mentor to do this
        * do as feature branch and do review of PR at start of next work day
