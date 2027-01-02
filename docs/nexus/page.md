# Nexus Mods page: what to fill in

Checked on 31 December 2026 against the Nexus rules and its public API. The form is visible only after login, so field names may differ. The owner creates and publishes the page.

## Basics

| Field | Value |
|---|---|
| Game | Kingdom Come: Deliverance II |
| Name | Cinema Lenses |
| Category | Visuals |
| Language | English |
| Version | same as the uploaded zip |
| Author | same as in the manifest of the mod |
| Description | all of `description.bbcode`, pasted in BBCode mode |
| Adult content | no |
| Requirements | none. Rain Lighting Fix is not one, the mod only works next to it. |
| Source code and other links | empty, or https://github.com/tomasmach/kcd2-cinema-lenses |

Short summary (at most 350 characters):

```text
Film lenses for photo mode, cutscenes and dialogues: anamorphic and vintage bokeh, flares, distortion, power windows, colour profiles and a macro probe. Freeze a dialogue with F3 and fly the camera around it. Keyboard, mouse or gamepad. Draws no lens and no blur while you play. Not official. The code was written by AI.
```

## Tags

- **AI-Generated Content** and **AI Media** are both required: AI wrote all the code, and the rules count page descriptions as media.
- Do not use **AI Assisted**. It is for mods led by a human with a little help from AI, and moderators ask for proof.
- "Generative AI Usage" in the game's list is not in the rules, the two above are enough.
- Others: Camera, Visual Effects/Particles, Lighting, English, Czech, Tested in Version 1.5.

The AI statement is in "AI disclosure" of the description. Update it when AI adds something new.

## Permissions

| Field | Value |
|---|---|
| Assets of others in the file | yes, modified game files |
| Upload elsewhere, modify, use parts in other mods | only with my permission |
| Convert to other games | not allowed |
| Use in paid mods or mods that earn Donation Points | not allowed |
| AI Modification & Training ("AI Training/Tool Usage" in the rules) | Ask me |
| Forks / Parallel versions | Ask me |

The last two are new and required for a new mod. Permission notes:

```text
The zip contains modified versions of a few shader and photo mode files of the game. They belong to their owners and I cannot give permission for them. For everything else please ask me first.
```

Money: do not register for Donation Points. Donations, Patreon and Ko-fi off, no link or mention.

## File

- One zip as the Main file, named "Cinema Lenses", version as in the zip.
- If the form can hide the mod manager button, hide it. The mod also has files in `Engine`, which a manager may not handle.
- Copy the last two versions from `mod/package/CinemaLenses-CHANGELOG.txt` as the changelog.

## Before publishing

1. Replace the `[IMAGE ...]` lines in the description with real game screenshots, or delete them.
2. The version in "What has been tested" must match the zip. The page describes 1.8.1, do not publish it with 1.8.0. Update the gamepad sentences if somebody has tried a real one.
3. Check that the main file of Rain Lighting Fix is still 1.0.2. Its page header says 1.0.1, the Files tab decides.
4. The installation must match `CinemaLenses-README.txt`.

## Risks

- Nexus forbids copyrighted content of others, game files included, without permission. The zip has modified game shaders, the photo mode menu and the weather list. Rain Lighting Fix also carries a modified game file and has been up since May 2025, which guarantees nothing.
- The publisher advises against real brands without permission. DZO, Helios and Petzval appear in the menu and on the page. Saying that we are not connected to the makers does not replace permission.

## Sources

- https://help.nexusmods.com/article/28-file-submission-guidelines
- https://help.nexusmods.com/article/180-ai-policy-changes-2026
- https://www.deepsilver.com/games/kingdom-come-deliverance-ii/news/modding-in-kingdom-come-deliverance-2
