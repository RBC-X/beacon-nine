--[[
	RadioBursts.luau

	The three radio bursts of Chapter 1.

	Each burst is a list of lines. A line has:
	  Who  - speaker name shown in the subtitle
	  Text - the subtitle text
	  Wait - seconds to hold the subtitle before the next line

	The server plays a burst by firing the "Subtitle" remote one line at a
	time and a voice sound alongside it. The journal stores only the id.

	Burst 1 is a tape in the boathouse, so it works without station power.
	Burst 2 plays when the radio set is switched on after the generator runs.
	Burst 3 plays when the dial is tuned to 91.5. It is the Keeper copying.
]]

local RadioBursts = {}

RadioBursts.List = {
	{
		Id = "burst_tape_boathouse",
		Title = "Tape: Mette's voice check",
		FoundAt = "Boathouse tape machine",
		VoiceSlot = "VoiceBurst1Mette",
		Lines = {
			{ Who = "Mette Vollan (tape)", Text = "Nine, Nine, this is Beacon. Voice check, watch two.", Wait = 3.0 },
			{ Who = "Mette Vollan (tape)", Text = "If you can hear me, key twice. I am not sure the aerial is up.", Wait = 3.5 },
			{ Who = "static", Text = "...", Wait = 2.0 },
			{ Who = "Mette Vollan (tape)", Text = "Nine, Nine, this is Beacon. Voice check, watch two.", Wait = 3.2 },
			{ Who = "unknown", Text = "Nine, Nine. This is Beacon. Voice check, watch two.", Wait = 4.0 },
			{ Who = "Mette Vollan (tape)", Text = "I did not say that. Ry, did you hear that? I did not say that.", Wait = 4.0 },
		},
	},

	{
		Id = "burst_radio_power",
		Title = "Burst: the chief's order",
		FoundAt = "Radio room, set switched on",
		VoiceSlot = "VoiceBurst2Ivar",
		Lines = {
			{ Who = "Ivar Thrane", Text = "All hands, listen once and do not key back.", Wait = 3.4 },
			{ Who = "Ivar Thrane", Text = "The light stays out. The hall lantern stays out.", Wait = 3.2 },
			{ Who = "Ivar Thrane", Text = "It reads us by what we give it. Light, noise, answer.", Wait = 3.4 },
			{ Who = "Ivar Thrane", Text = "Osk, put the plates away. Nine is not a number we keep.", Wait = 3.6 },
			{ Who = "static", Text = "Carrier stays open.", Wait = 2.4 },
		},
	},

	{
		Id = "burst_radio_tuned",
		Title = "Burst: 91.5",
		FoundAt = "Radio room, tuned to 91.5",
		VoiceSlot = "VoiceBurst3Copy",
		Lines = {
			{ Who = "91.5", Text = "All hands. All hands. All hands.", Wait = 2.8 },
			{ Who = "Ivar Thrane", Text = "The light stays out.", Wait = 3.0 },
			{ Who = "Mette Vollan", Text = "I did not say that.", Wait = 3.0 },
			{ Who = "Pell Osk", Text = "I set nine places tonight.", Wait = 3.2 },
			{ Who = "91.5", Text = "There are six of you in my hall.", Wait = 4.0 },
			{ Who = "91.5", Text = "Now there are five.", Wait = 4.5 },
		},
	},
}

RadioBursts.ById = {}
for _, burst in ipairs(RadioBursts.List) do
	RadioBursts.ById[burst.Id] = burst
end

return RadioBursts
