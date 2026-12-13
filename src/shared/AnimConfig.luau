--[[
	AnimConfig.luau

	The two Keeper keyframe sequences, built by `tools/make_anims.py`:

	  assets/anims/keeper_walk.rbxmx    9 keyframes, 3.20 s, loops
	  assets/anims/keeper_idle.rbxmx    5 keyframes, 8.00 s, loops

	Both are plain KeyframeSequences on a 13 joint R15 layout: Root, Waist,
	Neck, both shoulders, elbows, hips, knees and ankles. They carry no
	uploaded id, and Roblox cannot load a keyframe sequence from a local file
	in a live place, so AnimationId is empty and the clip is marked
	NeedsUpload.

	To finish the animations:
	 1. Open `assets/anims/keeper_walk.rbxmx` in Studio and upload it as an
	    animation on the same account as the place (right-click the
	    KeyframeSequence -> Save to Roblox, or use Animation Editor -> Export).
	 2. Copy the id, e.g. "rbxassetid://1234567890", into AnimationId below.
	 3. Give the Keeper rig a Humanoid with an Animator, then call
	    AnimConfig.play(rig, "KeeperWalk") from KeeperService.

	The Keeper has no Humanoid today (it is a part rig, and it has no health on
	purpose), so nothing in Chapter 1 can play these yet.
]]

local AnimConfig = {}

AnimConfig.Clips = {
	{
		Key = "KeeperWalk",
		Base = "KeeperWalk",
		File = "assets/anims/keeper_walk.rbxmx",
		AnimationId = "", -- needs an upload
		Length = 3.2,
		Looped = true,
		Purpose = "The Keeper crossing the hall: slow, wet, much too heavy.",
	},
	{
		Key = "KeeperIdle",
		Base = "KeeperIdle",
		File = "assets/anims/keeper_idle.rbxmx",
		AnimationId = "", -- needs an upload
		Length = 8.0,
		Looped = true,
		Purpose = "Standing in the fog, breathing, before it notices the player.",
	},
}

AnimConfig.ByKey = {}

for _, clip in ipairs(AnimConfig.Clips) do
	AnimConfig.ByKey[clip.Key] = clip
	clip.NeedsUpload = clip.AnimationId == ""
end

--- Play a clip on a rig that has a Humanoid and an Animator.
--- Returns the track, or nil while the clip has no uploaded id.
function AnimConfig.play(rig, key, speed)
	local clip = AnimConfig.ByKey[key]
	if not clip or clip.AnimationId == "" or not rig then
		return nil
	end

	local humanoid = rig:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		return nil
	end

	local animation = Instance.new("Animation")
	animation.Name = clip.Base
	animation.AnimationId = clip.AnimationId

	local track = animator:LoadAnimation(animation)
	track.Looped = clip.Looped == true
	track:Play(speed)
	return track
end

return AnimConfig
