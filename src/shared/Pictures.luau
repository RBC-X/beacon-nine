--[[
	Pictures.luau

	Every uploaded picture the interface can show, in one place, so a new id is
	one line here and no screen holds a number of its own.

	Each picture has:
	  Name   - the file name in assets/gui/
	  Id     - the rbxassetid string, ready for an ImageLabel.Image
	  Width  - pixel width of the uploaded file
	  Height - pixel height of the uploaded file
	  Where  - the screen that shows it

	An empty Id means the file is not uploaded. The slot stays in place: an
	ImageLabel with an empty Image draws nothing, so the picture appears as
	soon as the id is pasted in.

	Blocked = true means Roblox refused the file. The entry stays as a record
	with no id, so Pictures.has is false and nothing can draw it.

	Size is for the screens that need the shape. ImageLabel.ScaleType Fit and
	Crop already keep the shape; the numbers are here so a frame can be sized
	to the picture without guessing.
]]

local Pictures = {}

Pictures.DocumentPage = {
	Name = "document_page",
	Id = "rbxassetid://72664228217547",
	Width = 511,
	Height = 688,
	Where = "Journal, right panel, for a document",
}

-- Blocked. Roblox refused this file: it reads as a photo of people, and the
-- refusal put a moderation notice on the owner's account. No id is here, so no
-- screen can draw it. Do not upload it again.
Pictures.CrewPhotograph = {
	Name = "crew_photograph",
	Id = "",
	Width = 511,
	Height = 380,
	Where = "Nowhere. Roblox refused it as a photo of people.",
	Blocked = true,
}

Pictures.RadioFaceplate = {
	Name = "radio_faceplate",
	Id = "rbxassetid://95445081333628",
	Width = 511,
	Height = 380,
	Where = "Journal, right panel, for a radio burst",
}

Pictures.JournalCover = {
	Name = "journal_cover",
	Id = "rbxassetid://92794863672175",
	Width = 511,
	Height = 688,
	Where = "Journal panel backdrop, behind the list and the text",
}

-- Not uploaded. Roblox refused the file. Paste the id here when it exists.
Pictures.TitleBackdrop = {
	Name = "title_backdrop",
	Id = "",
	Width = 0,
	Height = 0,
	Where = "Chapter title screen, not built yet",
	NeedsUpload = true,
}

--- True when the picture has an id and can be drawn.
function Pictures.has(entry)
	return entry ~= nil and entry.Id ~= ""
end

--- Width divided by height. Used to size a frame to the picture.
function Pictures.aspect(entry)
	if entry == nil or entry.Width == nil or entry.Height == nil then
		return 1
	end
	if entry.Width == 0 or entry.Height == 0 then
		return 1
	end
	return entry.Width / entry.Height
end

return Pictures
