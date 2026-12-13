--[[
	Documents.luau

	The seven documents of Chapter 1. Server and client both read this file.
	The server only stores which ids a group has found
	(ReplicatedStorage.State attribute "DocsCollected"). The text lives here.

	Id          - permanent id. Never rename it once the chapter ships.
	Title       - the line shown in the journal list.
	Author      - shown under the title.
	Body        - plain text, line breaks allowed.
	Picture     - optional name of an entry in Pictures.luau, shown above the
	              text in the journal. A document without one shows its page.
	              Picture = false means no picture at all: the text fills the
	              whole panel.
	FoundAt     - internal note for the level builder. Not shown to players.
]]

local Documents = {}

Documents.List = {
	{
		Id = "doc_landing_notice",
		Title = "Salvage Dispatch",
		Author = "Halvard Salvage & Towing, 12 November 1981",
		FoundAt = "Dock, nailed to the crane post",
		Body = [[Crew: you are being paid for a pick-up, not a rescue.

The island has been sealed since the ninth of November. The station log
is the only thing we want. It is leather, roughly hand-sized, and it
belongs in the radio room.

Rules we will not repeat twice:

1. The boat stays tied at the landing. It is your way home.
2. Do not use the upper path after dark. The footbridge is condemned
   and the winch needs two hands.
3. Keep your torch off when you hear the foghorn. It is not a warning
   for you. It is how the island clears its throat.
4. Do not answer the radio. Not on any frequency. Not even if it is
   one of us.

We collect you at first light. If nobody is on the dock, we log the
island as empty and we do not come back.]],
	},

	{
		Id = "doc_boathouse_handover",
		Title = "Boathouse Handover",
		Author = "A. Ry, station engineer, 3 November 1981",
		-- No picture. This entry used to point at the crew photograph, and the
		-- journal showed an empty frame when Roblox blocked that file. The text
		-- takes the full height of the page, as the Hall Steward's Note does.
		Picture = false,
		FoundAt = "Boathouse, on the pump housing",
		Body = [[The pump is slow but it is honest. Six full strokes on the
handle and the bilge drops enough to get your boots out of it.

Do not stop at four. At four the water comes back through the drain
before you turn around.

The spare main fuse for the station is in the toolbox on the shelf,
above the tide line, behind the paint. I put it there in September
because the breaker panel in the machine room eats one a season and
the chief will not sign for a new box.

If the tape machine still has power, leave it. Mette used it to check
her own voice before a broadcast. She said she wanted to hear how she
sounded to the island.]],
	},

	{
		Id = "doc_bridge_notice",
		Title = "Footbridge Condemned",
		Author = "Board of Works, posted 1969, still there",
		FoundAt = "Path, on the winch post",
		Body = [[THIS BRIDGE IS NOT MAINTAINED.

The span is raised by the drum winch only. The drum has no ratchet.
A single hand on the crank will not hold it; the span drops as soon
as you let go. Two hands, two people: one turns, one crosses.

Single travellers must use the west ledge. It is longer. It is the
reason the notice is nailed here and not filed in an office.

The ledge is safe in calm weather. In weather it is not.]],
	},

	{
		Id = "doc_hall_steward",
		Title = "Hall Steward's Note",
		Author = "Pell Osk, cook, undated",
		-- No picture. Roblox refused the crew photograph, so this entry shows
		-- no image and its text takes the full height of the page.
		Picture = false,
		FoundAt = "Lower hall, on the long table",
		Body = [[I set nine places tonight. The chief counted six men at the table
and told me to take one away.

I did not take one away.

There were nine of us at the light in the spring. There are six of us
now, and the fog does not take men, it only takes their answers. If
I set six plates I am agreeing with it.

The chief has moved his chair to face the south window. He sits there
after the watch and does not eat. He says he is watching the water for
the supply boat. The supply boat came on Tuesday.

One more thing, and then I will stop writing about it. The lantern in
this hall is not wired to the generator. It never was. But it is warm
when the fog comes close, and cold when it goes. I do not know what
that means and I have stopped asking.]],
	},

	{
		Id = "doc_machinery_card",
		Title = "Machinery Card: Generator",
		Author = "A. Ry, station engineer",
		FoundAt = "Machine room, clipped inside the breaker panel",
		Body = [[GENERATOR START - READ THE WHOLE CARD

1. Inspect the breaker panel. If the main fuse is gone, do not bridge
   the contacts with wire. It will hold for an hour and then it will
   take the whole board with it.
2. Fit the fuse. It seats with a quarter turn. If it does not seat,
   the contacts are green. Scrape them.
3. Open the fuel valve at the line, one full turn, no more.
4. Crank the engine. It is heavy. Four seconds of steady pull, then
   let it breathe. It will catch on the second or third try.

Once it runs, the hall lights and the radio set come up together.
The radio set is on the same circuit because the chief wanted it so.

Do not run the generator with the machine room door open. The exhaust
goes into the hall and the hall has no vent since the storm.]],
	},

	{
		Id = "doc_log_page",
		Title = "Torn Log Page",
		Author = "Station log, 14 November 1981",
		FoundAt = "Radio room, under the receiver",
		Body = [[14 NOV. Watch 2. Wind SW 40. Fog to the rail.

2320 - Dead carrier on 91.5. No call sign.
2326 - Carrier still open. Mette keyed twice, no answer.
2341 - Voice on 91.5. It was Mette's voice. Mette was standing
       beside me with her hand on the key. She had not spoken.
2347 - It said the line she was about to say. Word for word.
       Then it waited for her to say it, like it was learning
       the shape of it.
0002 - Chief ordered the light doused and the hall lantern out.
       He says it finds us by the light. He says it finds us by
       the noise. He will not say how he knows.
0014 - The foghorn went nine times. It has never gone nine times.

We are six. It has our voices. I am writing this so that if the
next crew reads it, they know it did not come from the sea.]],
	},

	{
		Id = "doc_doctor_note",
		Title = "Physician's Note",
		Author = "Dr. U. Fisk, visiting, 6 November 1981",
		FoundAt = "Radio room, on the desk",
		Body = [[I came out with the supply boat to look at Osk's hands and I am
leaving with a page of notes about sleep.

All six report the same three things, in the same order:

- They hear the foghorn at different times. Mette hears it eleven
  seconds before Ry. Ry hears it before it sounds. Osk says he hears
  it from inside the hall, through the wall, from the direction of
  the water.
- They wake at 23:20. All of them. There is no bell at 23:20.
- They have stopped using the radio for anything but listening.

I examined each man. There is nothing wrong with any of them. That is
the part I cannot write in a report. Six healthy men, three shared
symptoms, and one of them is a sound that has not happened yet.

I advised the chief to close the station and rotate the crew out.
He said the light must stay manned.

I am not a brave man. I am on the morning boat.]],
	},
}

Documents.ById = {}
for _, doc in ipairs(Documents.List) do
	Documents.ById[doc.Id] = doc
end

return Documents
