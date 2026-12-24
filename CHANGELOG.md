# Changelog

Everything Aicord has added or fixed on top of [Paicord](https://github.com/llsc12/Paicord). The highlights are in the [README](README.md) and what's still to come in the [roadmap](ROADMAP.md).

## Unreleased

### Intelligence

- **Fixed** · Automatic translation never started: the task that triggers it hung on a view that stays empty until a translation exists, so it never ran. It now starts from the message itself
- **Fixed** · Translation is more reliable: a region in the language ("de-DE") no longer hides an installed language, a language that still has to be downloaded shows one "Download" offer with "Close" instead of nothing or a sheet that keeps coming back, the same message is no longer started twice, short or mixed-language messages are recognised more often, and translations run one at a time with the reader's own request first, so a message that scrolls away leaves the queue without breaking the session
- **New** · A translation now replaces the message text instead of showing under it. A line below says "Translated from …" and switches between the translation and the original (also in the message menu: Show Original / Show Translation); an edited message drops its old translation
- **New** · Translation is faster and is remembered: long messages are split into sentences and translated as one batch, several run side by side, messages just above and below the screen are translated ahead of time, and finished translations are kept on this device (in the system's cache), so reopening a channel shows them at once instead of translating again

### Settings

- **New** · Aicord in German: all 1,856 strings and the Shortcuts texts translated, counts in proper German forms, picked by the system's language or Aicord's own language setting

## 0.1.16 (December 2026)

### Tabs

- **New** · Channels in tabs, as in a browser: "Open in New Tab" in a channel's or conversation's menu opens a second one, and picking a channel anywhere opens it in the current tab. On the Mac and iPad the tabs are a strip above the chat (on the Mac ⌘T new tab, ⌃Tab and ⌃⇧Tab to move between them), with a mentions badge on each; on iPhone the chat's toolbar shows how many are open and lists them, with New Tab, swipe to close and a tap to switch. Tabs are kept between launches and drop servers you left

### Chat

- **Fixed** · On the Mac, opening a channel on a server with tens of thousands of members froze the app for seconds or stopped it responding: the member list now builds only the rows on screen
- **Fixed** · Videos in messages crashed Aicord on the Mac and on iOS showed the crossed-out "can't play" icon until a second tap: they now open in the viewer and play there in the system's own player, one player per video, with sound also when the silent switch is on
- **Fixed** · On iOS, tapping the quoted original above a reply did nothing: the whole line now jumps to the original and loads it when it is further back, as Show Thread does

### Intelligence

- **New** · Live Text in the image viewer: select and copy text in an image, look things up and open links, dates and codes found in it, on iPhone, iPad and Mac. The image is read on this device only while it's open, never in the background
- **New** · Index Channel finds images by the text in them: with Read Text in Images (on by default, also in Settings → Intelligence), Vision reads the channel's images on this device while it builds the index, so a search like "screenshot with a 404 error" finds the message with that screenshot, marked "In an Image". Ask About This Channel reaches them too. Spoilers and media hidden by your filters are left out
- **New** · Image descriptions are kept: a description an API model wrote (Describe Images, or VoiceOver with the API model) is saved on this device and used again instead of sending the image a second time, shown over the image in the viewer and added to the channel index. Regenerate asks for a new one. Descriptions are never asked for on their own
- **Fixed** · Describe Images and VoiceOver descriptions saw only the middle of wide or tall images: the copy asked from Discord's media proxy was cut to a square. It now keeps the image's proportions

## 0.1.15 (November 2026)

### Notifications

- **New** · Notifications Through the Mac: Aicord on iPhone and iPad can take its message notifications from Aicord on your Mac, so they arrive also while Aicord there is closed. The Mac keeps the Discord connection and hands each notification to the other device through your own iCloud, with no server of ours and no account token leaving your devices. Pick "Message Notifications From: Your Mac" on iPhone or iPad and turn on Notifications Through the Mac on the Mac, both signed in to the same Apple Account. Bursts become one notification plus "N new messages", tapping opens the channel, Reply and Mark as Read work from the notification, and records are deleted from iCloud after an hour. Works only while the Mac is on, awake and running Aicord, and only in builds signed with Aicord's own Apple account (AltStore PAL and the Mac app), not in sideloaded ones

### Mac

- **New** · With the MCP server or Notifications Through the Mac on, closing the last window leaves Aicord running in the menu bar without its windows and Dock icon, so both keep working. The menu shows what runs and opens Aicord again; ⌘Q quits as before, and with both off the red button closes the app as before. Can be turned off in Settings → Advanced

### Fixed

- **Fixed** · Tapping a notification while Aicord was closed crashed it on iPhone, and a notification, widget or link that opened Aicord from closed landed on the last channel instead of its own
- **Fixed** · Reply and Mark as Read on a notification did nothing while Aicord was closed; they now need the device unlocked

## 0.1.14 (November 2026)

### Shortcuts

- **New** · Open Channel can pick a server (or Direct Messages) first, and then lists all of its channels, so any channel can be chosen, not only the first 60

### Messages

- **New** · The Stickers tab has Discord's own sticker packs after your servers' stickers. Anyone can send them, without Nitro, in servers and DMs
- **New** · "Remove Location from Photos and Videos": MOV and MP4 videos lose their location, device and owner details before upload, without re-encoding. A video whose location can't be removed isn't sent

### Direct messages

- **New** · In the DM profile panel, the conversation actions are a column of buttons under Add Friend, instead of a menu behind a … button

### Fixed

- **Fixed** · Joining a server from an invite link, or sending a friend request from Add Friend, when Discord asks for a captcha: the captcha flashed and closed behind the invite or Add Friend window, and nothing happened

## 0.1.13 (November 2026)

### Direct messages

- **New** · Conversation actions: right-click on the Mac, long press on iPhone and iPad, the … button next to Add Friend in the DM profile panel, and the chat's … menu. Mark as Read, Remove Friend, Ignore or Unignore, Block or Unblock, and Close DM (it leaves the list, the history stays and a new message brings it back) or Leave Group. Blocking, removing a friend and leaving a group ask first. On iPhone a swipe closes a DM

## 0.1.12 (November 2026)

### Sign-in

- **New** · "Try the Demo Without an Account" on the sign-in screen opens Aicord on made-up servers, DMs and people, with no Discord account and nothing sent over the network. Messages you send, edit or delete and your reactions show up as they would for real. Logging out ends the demo and puts your settings back; your real accounts stay untouched. Made for App Review, which needs a way into the app without a Discord login

## 0.1.11 (November 2026)

### Voice

- **New** · Share your screen from iPhone and iPad: the call bar's button opens the system's Start Broadcast sheet, and the whole screen, other apps included, goes out as a Go Live until you stop it. Not tested against a live call yet

## 0.1.10 (November 2026)

### Voice

- **New** · Settings → Voice & Video picks the camera for calls: any connected camera on the Mac, front or back on iPhone and iPad. It replaces the "Coming Soon" row that was left there after video arrived

## 0.1.9 (November 2026)

### Fixed

- **Fixed** · On the Mac, the camera can be turned on in a call: the app's sandbox had no camera access, so 0.1.8 always answered that camera access was off

## 0.1.8 (November 2026)

### Voice

- **New** · Other people's cameras and Go Live streams, in server voice channels and in DM calls: while you're connected, the chat lists who has video on, and picking people plays them above the messages, several side by side, or one full screen (in a window of its own on the Mac). A stream comes with its sound. Video is only received for what you're watching. Go Lives nobody is watching yet show Discord's latest still of them
- **New** · Your own camera in voice channels and calls, from the call bar on iPhone, iPad and Mac, with a small picture of what the others see
- **New** · Share your screen from the Mac: the call bar's button opens the system's picker for a display, a window or an app and shares it as a Go Live
- Video is new and has not been tested against a live call yet

## 0.1.7 (November 2026)

### Chat

- **Fixed** · Scrolling a chat on iPhone and iPad is smooth: the messages are in a collection view that reuses its rows, so scrolling up through history no longer stutters, and a page of older messages loading no longer moves what's on screen
- **Fixed** · Messages sent while Aicord was in the background or reconnecting show up as soon as the chat is back on screen, instead of a few seconds later or not until the next message
- **Fixed** · Older history loads 100 messages at a time and comes in as one update; opening a channel, pictures and GIFs appearing, the offline copy and Spotlight indexing no longer hold up the interface

### Fixed

- **Fixed** · On the Mac, a channel opened in its own window is titled with the channel's name and keeps it while a sheet or a popover is open
- **Fixed** · The last strings that were still in English in the Polish version (the channel shortcuts in the menu, a few tooltips and VoiceOver labels) are translated

## 0.1.6 (November 2026)

### The Mac app

- **New** · Settings on the Mac is a real Settings window: tabs in the toolbar (Account, Profiles, Privacy, Appearance, Chat, Voice & Video, Notifications, Intelligence, Keybinds, Advanced, About) instead of the iPad's sidebar, and a further page (Keywords and Patterns, Custom Themes, Link Rules…) opens as a sheet with Done
- **New** · Server Settings on the Mac open in a window of their own, one per server, which can stay open beside the chat
- **New** · On the Mac, Pinned Messages and Threads drop from their toolbar buttons as popovers, and Add Reaction opens the emoji picker as a popover on the message
- **Fixed** · On the Mac, an open sheet or popover no longer replaces the window's title (the channel became "Pinned Messages" or the server's name)
- **Fixed** · On the Mac, the chat and the message field take the window's background with the built-in themes, so the chat matches the sidebar and the member list; a custom theme keeps its colour
- **Fixed** · On the Mac, File → New no longer offers an empty channel window

### Look

- **New** · On iPhone and iPad the message field and its buttons are glass floating on the chat, and the last messages fade out above it; the bar of another colour under the chat is gone

### Fixed

- **Fixed** · On the Mac, the global Quick Switcher shortcut really brings back a minimized Aicord window now (0.1.5 still skipped it: a minimized window says it can't become the main one)

## 0.1.5 (November 2026)

### Fixed

- **Fixed** · On the Mac, the global Quick Switcher shortcut brings back a minimized Aicord window instead of doing nothing
- **Fixed** · A file too large for Discord now says why it wasn't sent through an upload service: none is chosen in Settings → Chat, the one chosen isn't fully set up, or the file is over that service's limit too

## 0.1.4 (November 2026)

### Writing and sending

- **New** · Typing privacy in Settings → Chat: send the typing indicator always, only in direct messages, or never; when it's off Aicord simply doesn't tell Discord you're typing
- **New** · Pasted links lose tracking parameters (utm_…, fbclid, gclid, the si of YouTube and Spotify shares, X, TikTok, Amazon, Reddit and newsletter tags), with a switch for each rule in Settings → Chat → Link Rules; on unless turned off
- **New** · Private file names: attachments go up under a random name with the same extension, spoilers stay spoilers; and Remove Location from Photos takes GPS, camera, lens and date details out of JPEG, HEIC, PNG and TIFF photos before they're sent, keeping their orientation
- **New** · Long messages: text over 2,000 characters (4,000 with Nitro) goes as several messages, split between paragraphs, lines and sentences and never inside a code block (a block too long for one message is closed and opened again); the field and Formatted Message show how many messages it will be
- **New** · Files too large for Discord can go to a service you choose in Settings → Chat (catbox, litterbox or your own S3 or R2 bucket), and their link goes into your message; Aicord asks before every file
- **New** · Stickers in the picker: your servers' stickers, the server you're in first, with search; stickers you can use are sent as stickers
- **New** · Emoji and stickers without Nitro, off unless turned on: ones you can't use go into the message as a link to their image; reactions are unchanged

### Apple system integration

- **New** · Focus filter: in Settings → Focus, a Focus can set your Discord status and mute chosen servers in Aicord (only direct mentions notify); your status comes back when the Focus ends
- **New** · On the Mac, a Quick Switcher shortcut that works from any app (Settings → Keybinds → Global, ⌃⌥Space by default) brings Aicord forward with the switcher open

## 0.1.3 (November 2026)

### Fixed

- **Fixed** · On the Mac, opening a forum no longer crashes the app (moving between forums, announcement and text channels quit it); the forum's post search sits above the posts
- **Fixed** · On the Mac, the server management pages (Channels, Roles, Emoji and Stickers, AutoMod, channel permissions) show their add button again, in a bar under the list, so New Channel and New Category can be reached

## 0.1.2 (November 2026)

### Voice

- **New** · Stage channels: they open their text chat with a Stage panel above it (topic, speakers with speaking rings, the audience with raised hands), you listen from the audience, request to speak or lower your hand, take up an invitation to speak or stay in the audience, and go back to the audience; the call panel shows the Stage and puts the hand where the microphone was, and the channel list shows the topic, the speakers and how many listen
- **New** · Stage moderators start a Stage with a topic, change the topic, end it, go on stage themselves, and invite people to speak or move them back to the audience; Stage is a channel type in New Channel (it needs a Community server)

## 0.1.1 (November 2026)

### MCP server

- **New** · More for assistants through the MCP server:
  - Search by person (a name or user ID), mentioned person, kind (`has`: image, link, file, poll…), people, bots or webhooks, pinned, date range and oldest first, 25 a page with paging, and a regular expression on top of the results
  - Reading before or after a message or date, around a message, or from a pasted message link, and looking through up to 1,000 messages for a regular expression
  - Threads and forum posts: listed with their opening message, and readable like channels
  - New tools: find members, recent mentions, unread servers and channels, pinned messages, scheduled events, and who is in voice and streaming
  - Channels come under their categories with their kind, topic, unread and mention counts; every message has its author's ID; dates are in the Mac's time zone
- **Fixed** · The MCP server lists only the channels you can see in a server, even one you haven't opened in Aicord, and says what Discord answered (403, 404, rate limit) instead of "DiscordHTTPError error 1"

### Fixed

- **Fixed** · On the Mac, Settings → Notifications no longer crashes when you open the list of servers and channels (Only Selected) or of people for direct messages; the list's search field sits above it
- **Fixed** · The servers and channels lists in Settings → Notifications show only channels you can see, also in servers you haven't opened

## 0.1.0 (November 2026)

### Voice

- **New** · Voice: join server voice channels and start or join DM and group calls, end-to-end encrypted with DAVE; a call panel with mute, deafen and disconnect (a tab bar accessory on iPhone), who is in each voice channel with speaking rings, push-to-talk, and Settings → Voice & Video for devices, volumes, input mode and voice processing

### Intelligence

- **New** · Intelligence settings: Apple Intelligence on device or any OpenAI-compatible API (key in the keychain, model list, Test Connection), with direct messages off by default and a note on every feature saying where messages go
- **New** · Translate in the message menu and automatic translation of chosen languages, with Apple's Translation on device; Show Original takes it away
- **New** · Summarize a channel's unread or last 100, 500 or 1000 messages, in stages on device, with links back to each point's messages
- **New** · Catch Up in a server's or channel's menu: a few points per unread channel
- **New** · Explain Context: what a message in a busy channel answers, from its replies and the messages around it, with Show Conversation
- **New** · Ask About This Channel, Explain Slang and Terms, thread and reply summaries; the model can search Discord, read around a message and follow replies, within a fixed number of lookups
- **New** · Search with a Sentence turns a request into Search's server, channel, person, date and has filters, then lists the results most relevant first, ranked on the device by meaning and shared words (also file names); when no message has all the keywords it ranks the latest messages there instead
- **New** · Index Channel in the channel's Intelligence menu keeps a channel's last 500 to 5,000 messages on the device, searchable by meaning, with its size, Add New Messages and Delete Index; Ask About This Channel also reads the older indexed messages that fit the question
- **New** · Local language model servers work: Ollama or LM Studio on this computer or your network over plain HTTP, with `localhost:11434` filled in as http and iOS asking for local network access
- **New** · With VoiceOver on, images without alt text are read out with the text found in them on this device, or with a short description from your API model if you turn that on in Settings → Intelligence; spoilers and hidden sensitive media are never read
- **New** · When the model searches Discord to answer, it gets the results closest to the question rather than just the newest, and Ask About This Channel on the device reads the messages that fit the question best
- **New** · Important messages from muted channels, judged by the on-device model; scam warnings in DMs from strangers; text and descriptions of images
- **New** · Filtered words, blocked people, spoilers and hidden sensitive media never reach a language model
- **New** · Channel Intelligence (summaries, Ask About This Channel, Index Channel) moved from the ✨ toolbar button to an Intelligence submenu in the channel's long-press menu and a menu under the channel's name in the chat; the toolbar button is gone
- **New** · Explain Context and Summarize Replies read the whole reply thread (the chain up to where it started, fetched when it isn't loaded, plus loaded replies to any of it), not just two or three replies; Explain Context gives the model the closest part of it that fits its budget
- **New** · Message Intelligence answers are kept for the session: opening a message an answer cites and coming back shows the same answer at once, with Regenerate to work it out again

### Messages, search and chat

- **New** · Media, Links and Files: every image, video, link and file of a channel or DM in one place, from the chat's … menu, a channel's long-press menu or the person's profile. It starts with the loaded messages and pages through Discord's search as you scroll; images and videos open in the viewer, and each item jumps to its message
- **New** · Remind Me in the message menu (in 1 hour, in 3 hours, tomorrow morning or a custom time): a local notification that opens the channel on the message. Save Message keeps messages in a list with the author, channel and a preview. Both, and the ghost pings, live under Saved (in Messages on iPhone, above the direct messages on Mac and iPad), only on this device
- **New** · Aicord Alerts in Settings → Notifications: ghost pings (a message that mentioned you, your role or everyone was deleted) with a notification and a list, keywords and regular expressions for everywhere or chosen servers and channels, and people to watch. They notify even where Discord stays quiet, from messages Aicord already receives
- **New** · YouTube and other video links show a card with the channel, title and a thumbnail with a play button; tapping opens the video in its app or the browser. Poll results and AutoMod alerts get cards too, so no more “Unsupported embed type”
- **New** · Add Friend by username from Messages → Friends, with clear errors, and from people's profiles
- **New** · Invite People from the server menu and Server Settings: pick the channel, expiry and use limit, then copy or share the link
- **New** · Server Settings → Invites lists the server's invite links with their channel, who made them, uses and expiry, and revokes one after a confirmation
- **New** · Leave Server in a server's menu and in Server Settings, after a confirmation; it isn't offered to the server's owner
- **New** · Server invite links in chat show the server with a Join button, or Open if you're already in it; tapped invite links open the same preview
- **New** · Forward messages to up to five DMs, group chats or channels with an optional comment; forwarded messages show where they came from, and tapping the source opens the original
- **New** · Message Requests and Spam folders in Messages (on Mac and iPad above the direct messages): accept, ignore or reject requests, move messages out of spam or delete them
- **New** · Friend requests: Incoming and Sent tabs in Friends with accept, ignore and cancel, and a badge that updates live
- **New** · Search opens a message result at the message and highlights it, and filters by date range and by a regular expression
- **New** · Show Thread in a reply's menu: the whole reply thread, oldest first, with the message you came from highlighted; tap one to jump to it in the channel
- **New** · Rebuilt message menu: a row of quick reactions from your favourite and most used emoji, tidier groups, and a working Mark Unread; the empty Apps, Thread and Forward items are gone
- **New** · One search for servers, channels, people and messages: pick a server, channel or person and the next results narrow to it
- **New** · Long press (right click on Mac) a server or channel for Mark as Read, Pin to Top (kept in Aicord), Mute for 15 minutes to until you turn it back on, and Notify with @everyone and role mention switches, saved to your Discord account; Server Settings… gathers a server's notifications, DM, message request and activity exceptions and links to its server profile
- **New** · The emoji picker only offers emoji you can actually use: without Nitro that's standard emoji and the still ones from the server you're in, which comes first; an option in Settings → Chat shows the rest locked
- **New** · Optionally show the channels you can't view, locked, with their topic and which roles can view them (never their messages), from Settings → Chat
- **New** · Optional message logging in Settings → Chat: other people's deleted messages stay in the chat marked in red, and edited messages show what they said before; kept only in memory, cleared when you quit or turn it off
- **New** · Media Discord flags as sensitive is blurred or blocked in chats according to those settings, and an optional word filter hides matching messages behind a tap (also in reply quotes, mentions and search results), using the community LDNOOBW lists (CC BY 4.0) plus your own words

- **New** · Bot messages built from components (Components V2, e.g. MonitoRSS feeds) show as Discord draws them: cards with an accent bar, sections with a thumbnail or button, text, image galleries, files, separators, link buttons that open their page, and buttons and menus shown read-only; older bot messages show their buttons and menus under the embeds too
- **New** · Forum and media channels open: their posts, most recently active first (or newest), with tags to filter by, each with its title, tags, author, opening line, picture, reply count and last activity; a post opens in the chat, with a button back to the list. Other channels Aicord can't show yet (stage, directory) offer Open in Browser instead of doing nothing
- **New** · Discord's system lines show as quiet grey notices instead of a red “Unsupported message type”: pins (with Show Message), new threads (with Open Thread), the message a thread started from, boosts and boost levels, channel name and icon changes, followed announcement channels, DM and group calls with their length or a missed call, people added to or leaving a group, AutoMod blocks, Stage events, closed polls and the rest; context menu commands show like slash commands
- **New** · Polls: the question, answers with emoji, vote bars with counts and percentages, time left, one or several answers, Show Results, Vote and Remove Vote, updated live as people vote
- **New** · Create Poll in the message field's + menu: a question, up to ten answers, how long it stays open and whether people can pick more than one
- **New** · Pinned Messages in the chat's toolbar menu, and Pin or Unpin Message in a message's menu; tapping a pin jumps to it
- **New** · Threads in a text or announcement channel's toolbar menu: active and archived threads, each opening in the chat with a button back to the channel
- **New** · Slash commands: type `/` for the commands of the server's bots, the DM's bots and apps on your account, then fill in the options (text, numbers, choices, people, channels, roles, with the bot's suggestions where it offers them) and Send runs it like Discord's own apps
- **New** · Bot buttons and select menus work, in older bot messages and Components V2 alike: a tap or a pick goes to the bot like in Discord, with a spinner while it answers and “This interaction failed” when it doesn't. Selects open a list with the bot's options or the server's people, roles and channels, one tap or several with Done
- **New** · Bot modals open as a native form (text fields, menus, lines of text) and are sent with Submit; replies only you can see say “Only you can see this” with Dismiss, and a bot that is working on it shows “… is thinking”
- **New** · Apps in the message menu runs bots' message commands, and user commands on the author; slash commands take files for attachment options
- **New** · Forum channels: New Post (title, message, tags, with the forum's required tag) and search posts by title
- **New** · Voice messages: hold the microphone next to the message field on iPhone and iPad (slide left to cancel), or click it on the Mac and press Send; sent as Opus with a waveform and length, like Discord's apps
- **New** · Server rules and Channels & Roles: a server that asks you to agree to its rules shows that above its channels, and its onboarding questions give you roles and channels; both open by themselves the first day after joining and Channels & Roles stays in the server menu
- **New** · Server events in the server menu and above the channels when there are any: when and where, the picture and description, how many are interested, and Interested to add or take back yours
- **New** · Apps that open an Activity (Wordle and the like) no longer leave silence: the chat shows the app with its icon, how many are playing and Open in Discord, and game invites in messages get the same card
- **New** · Message formatting: select text in the message field for a Formatting submenu (bold, italic, underline, strikethrough, spoiler, code, link) in the system edit menu on iPhone and the right-click menu on the Mac, with ⌘B, ⌘I, ⌘U, ⌘⇧X and ⌘K; doing it again takes the formatting off
- **New** · Formatted Message under the + next to the message field: a bigger editor with a live preview, and buttons for headings, small text, lists, quotes, code blocks with a language, timestamps (date and style, shown in each reader's time zone), mentions and server emoji; Send, or Move to Message Field
- **New** · Export Channel… in the chat's … menu: the last 100 to 5,000 messages or everything since a date, as Markdown or PDF, with attachments as links, for the share sheet. Fetched one page at a time, about a second apart
- **New** · Private notes and tags about people, in their profile, only on this device; tags show next to names in the member list, and the profile lists the servers you share
- **New** · Offline reading: the newest 100 messages of the last 40 channels you opened stay on the device, readable from Settings → Advanced → Offline or from the connecting screen; the chat says Offline when there's no network
- **New** · Ghost pings also catch a mention edited out of a message, not only deleted messages

### Apple system integration

- **New** · Spotlight finds your DMs, channels and saved messages and opens them in Aicord, a saved message right at the message. Only names go in, plus the text of messages you saved; Settings → Advanced → Spotlight turns it off, and turning it off or logging out removes everything
- **New** · An Unread widget for the Home Screen, the Lock Screen and the Mac: mentions, unread DMs and servers with unread, and the channels with the most mentions, as of the last time Aicord was open. The widget never connects to Discord and holds no token; tapping a channel opens it
- **New** · A Live Activity for voice calls on iPhone: the channel or DM and how long you've been in it on the Lock Screen and in the Dynamic Island, with mute and disconnect buttons
- **New** · Shortcuts and Siri: Open Channel (any server channel or DM) and What's New in Server, which summarises a server's unread channels with Intelligence, like Catch Up
- **New** · Handoff: the channel open on one device can be picked up on the other

### Server management

- **New** · Create a Server from the + at the end of the server list: empty, or from a template link (discord.new/…) after a look at the template; the new server opens at once
- **New** · Moderate from a member's profile (also opened from the member list) or a message's menu: timeout (60 seconds to a week), remove a timeout, kick and ban (deleting their messages from the last hour to 7 days), each with a confirmation and an optional reason for the audit log. Shown only with the permission and for people below your highest role, never for yourself or the owner
- **New** · Roles… for a member: give and take the roles below yours
- **New** · Server Settings → Server Management, for moderators: Channels (create channels and categories; edit name, topic, slowmode, age restriction and category; delete after a confirmation; drag to reorder within a category), Roles (create; name, colour, display options and the common permissions; delete after a confirmation), Bans (with reasons, unban after a confirmation) and the Audit Log (who did what, with reasons, 50 at a time)
- **New** · Channel and category permissions: allow, inherit or deny each permission for a role or a member, and remove an override
- **New** · Drag roles into a new order, and categories in Category Order; every permission Discord has in the role editor, grouped like Discord's list, and role icons (an emoji or an image) on servers with the perk
- **New** · AutoMod: custom keywords and regular expressions, commonly flagged words, mention spam with raid protection and suspected spam; block with a message, alert a channel or time the member out, with roles and channels it skips
- **New** · Emoji and Stickers: upload, list and delete the server's emoji and stickers, with Discord's size limits checked first
- **New** · Delete Server for the owner, after typing the server's name; with two-factor authentication Discord asks for a code first

### Settings

- **New** · Settings → Content & Social: sensitive and graphic media (show, blur or block), keyword filters, DM spam filter, message requests and who can send you friend requests, saved to your Discord account
- **New** · Settings → Data & Privacy: activity privacy (share your activity, in new servers, who can join without asking, recent games), how Discord may use your data, and requesting a copy of your data
- **New** · Settings → Authorised Apps: the bots and sites you signed in to with Discord, what each may do in plain words, and deauthorising one after a confirmation
- **New** · Settings → Advanced → Updates: once a day at launch Aicord asks GitHub for the newest release and shows a banner with a download link; a switch turns it off and Check Now asks right away
- **New** · Settings → Devices: where your account is logged in (system, client, approximate location, last used), with this device marked, and logging out one device or all others after a confirmation
- **New** · Settings → Connections: your linked accounts (Spotify, Steam, GitHub…) with toggles for showing each on your profile, its details and its activity as your status, removing one after a confirmation, and a link to add new ones on discord.com
- **New** · Settings → Appearance: Light, Dark or Automatic, an accent colour that can also tint the tab bar and icons, text size and font (System, Rounded, Serif, Monospaced), Reduce Motion, and Discord's animated emoji, GIF autoplay, sticker animation and image description settings, saved to your account
- **New** · Settings → Chat: Cozy or Compact message display (no avatars, time and name on the message's line), Discord's options for reactions, link previews, uploaded and linked media, spoilers (now also covering spoiler images) and converting emoticons like :) to emoji when sending, saved to your account
- **New** · Notifications for messages, sent by Aicord itself while it runs (on iPhone while it's open and briefly after): they follow each server's and channel's settings from Discord, with direct messages from everyone, friends, chosen people or all but some, only selected servers or silencing servers and channels on your account, keywords, @everyone and role mentions, quiet hours and Do Not Disturb, a hidden preview, Reply and Mark as Read, and an unread badge on the app icon
- **New** · Settings → Language: Discord's language, saved to your account, and the app's language with a link to the system's per-app setting
- **New** · Aicord in Polish: all 1,440 strings translated, counts in proper Polish forms (1 / 2–4 / 5+), picked by the system's language or Aicord's own language setting
- **New** · Settings → Advanced: Developer Mode for Copy ID in menus, image cache size with Clear Cache, and viewing or sharing the app's logs; the separate Debug page is gone
- **New** · Settings → My Account shows your account details and accounts, and Keybinds lists the shortcuts
- **New** · Scan QR Code on iPhone uses the whole screen for the camera, starts over after a code that isn't a Discord login, and explains how to allow camera access when it's off
- **New** · About Aicord in Settings with version, licence and a link to this repository

### Profile and status

- **New** · Working status picker (online, idle, do not disturb, invisible) and a custom status editor with emoji and "clear after", saved to your account so other clients see it
- **New** · Custom rich presence ("Playing …", "Listening to …") with images, timers, party size and buttons, a live preview, and a "Share my activity" switch; your Discord application ID lives in Settings → My Account and is checked before saving
- **New** · Edit your profile in the app: display name, pronouns, about me and avatar, plus a nickname and pronouns per server
- **New** · "Member since" on your profile, and Log Out next to account switching

### App and design

- **New** · Home and the member list are native lists: channels are a sidebar on Mac and iPad and an Apple Music–style plain list on iPhone, with collapsible categories that remember their state, system selection, and corners and backgrounds that match in light and dark
- **New** · A Safari extension (iOS and macOS) opens discord.gg and discord.com/invite links in Aicord instead of the website; Settings → Advanced → Safari Extension explains how to turn it on, and the first invite preview offers to show you
- **New** · Channels & Roles and the server rules look native: rounded cards with emoji and a clear selected state, numbered rules with an agree card, the action in a glass button at the bottom, and rows above the channels without an opaque cell or separator
- **New** · Liquid Glass app icon made in Icon Composer, with light, dark and tinted variants
- **New** · iOS draws the app with Liquid Glass: the compatibility flag that kept the old look is gone, the tab bar is the system glass one and lists scroll underneath it
- **New** · iPhone tabs are Home, Messages, Search and Settings; Messages holds direct messages, group chats, mentions and friends, and your status and activity sit behind a profile card at the top of Settings
- **New** · Settings is a tab on iPhone; the empty Notifications tab is gone
- **New** · Channel categories start expanded and have cleaner headers with a hairline between them
- **New** · Logging goes through `os.Logger` instead of capturing stdout into memory
- **New** · A more native Mac window:
  - the title is `#channel` and the subtitle is its topic (or the server), and the duplicate channel menu is gone from the toolbar
  - Intelligence, Pinned Messages and Threads are toolbar buttons
  - search is a toolbar field: ⌘F focuses it, and Return opens Search with the text
  - the member list toggles with ⌥⌘I
  - the server rail is narrower, with smaller icons
  - the message field is a bordered field like the one in Messages, not an iPhone pill
  - message groups sit closer together, and member rows highlight on hover
- **New** · More of the Mac menu bar:
  - Go menu: ⌘1…⌘9 open servers in the server bar's order
  - Previous and Next Channel (⌥⌘↑ / ⌥⌘↓) and Next Unread Channel (⇧⌥⌘↓)
  - Server Settings… for the open server

### Library

- **New** · The Discord library is now Aicord's own `AicordKit`: bot-only endpoints, sharding and bot authentication are gone, and large message and user models are stored more compactly, so the compiled code is 42% smaller and the Mac app went from 60.9 MB to 51.5 MB
- **New** · The Mac app is called Aicord in the menu bar and the Dock
- **New** · The Mac gets its own window layout: the system sidebar and toggle, the channel and server as the window's title and subtitle, a toolbar with Search (⌘F) and the member list (⌥⌘M) in an inspector, a Go menu (Direct Messages ⌘0, Open Channel in New Window ⇧⌘O, Mark Channel as Read ⇧⎋), channels in windows of their own from their menu, and Settings as the system Settings window
- **New** · A read-only MCP server for Claude and other assistants on the Mac: the `aicord-mcp` helper lists servers, channels and (if you allow it) direct messages, reads and searches messages through the open app, with Allow MCP Server, a copyable configuration and Reset Key in Settings → Advanced; the helper ships inside the app (`Contents/Helpers`), so there's nothing to install, and it can't send or change anything
- **New** · Release workflows (not yet run): a `v*` tag builds an unsigned iOS app for AltStore and SideStore, attaches it to a GitHub release and publishes an AltStore source on GitHub Pages; a signed and notarized Mac build waits for its secrets
- **New** · Discord data that Aicord only receives is decode-only, so the iOS app is 0.7 MB smaller (44.9 → 44.2 MB) and the Discord models 7% smaller
- **New** · PaicordLib understands newer message payloads: voice message attachments, forwards, message requests and forum tags on channels (from [@tylertms](https://github.com/tylertms)' upstream PRs)

### Fixed

- **Fixed** · Delete Server and server management were missing from a server's settings on the Mac when they were opened from the server icon's menu before the server had been opened; Delete Server is also red there now
- **Fixed** · The member list sometimes stayed empty. Opening a server dropped the member list subscription a channel had just sent, nothing asked for the list again after Discord invalidated it or after a reconnect, and on the Mac a channel could be opened before its server was known
- **Fixed** · The member list scrolls smoothly with many members: a change to one member or one presence now refreshes only that row, not every row and the whole list (measured with 600 members: 8 row refreshes instead of 4,800 per 8 updates)
- **Fixed** · Picking a server in Search on iPhone opened a black screen instead of the server; it now shows the server's channels on Home
- **Fixed** · Scrolling the chat jumped: rows no longer re-render when a scroll starts or ends, the scroll position no longer redraws the whole chat, and only a new message animates, not every reaction or embed that arrives
- **Fixed** · The chat loads older history again as you scroll up, a page at a time, through to the start of the channel, with a small spinner at the top; the messages on screen stay where they are when a page comes in (it used to jump, which is why Paicord turned paging off)
- **Fixed** · Smoother chat scrolling: the whole chat no longer redraws as each row scrolls past or as server members load, link embeds no longer change height as they scroll into view, and reading older history isn't cut short when new messages arrive

- **Fixed** · The attachment viewer on iPhone and iPad opened on the first image instead of the one tapped when a message had several
- **Fixed** · Tapping a notification sometimes did nothing: it could reach a window state that wasn't on screen
- **Fixed** · Deprecated `Text` concatenation in system messages, now string interpolation
- **Fixed** · A message right after a system line from the same person no longer joins onto it as if it were the same message
- **Fixed** · Slash commands of a server whose bots also have user or message commands showed only the account's own apps (the command list failed to load), and a server bot's command was refused with “Unknown Integration”
- **Fixed** · Messages with components no longer show “ComponentsV2 unsupported”, and forum, media and stage channels are no longer greyed out rows that don't open
- **Fixed** · A message's components decode properly: v1 action rows were always mistaken for v2, and one unknown component no longer breaks the message
- **Fixed** · Mac: the right-click menu shows quick reactions again, and the emoji picker shows the server's own emoji (it now knows which server it was opened in)
- **Fixed** · Picking an emoji next to the message field puts it in the message instead of just closing the picker
- **Fixed** · Forward on iPhone: Send stays above the keyboard instead of disappearing from the navigation bar while you search
- **Fixed** · iPhone opens on Home instead of an empty chat screen, and the channel list's background reaches under the tab bar in the dark theme
- **Fixed** · Unread direct messages arriving while the app runs now count towards the Messages badge
- **Fixed** · Edit Message in a message's menu on iPhone opens the editor instead of doing nothing
- **Fixed** · Colours in imported JSON themes are read correctly instead of coming out transparent
- **Fixed** · The macOS app no longer crashes a few seconds after loading: the chat and the member list stopped fighting over column widths, and the window now opens at a sensible size
- **Fixed** · The member list no longer scrolls itself out of view when it opens
- **Fixed** · Channel names in the title bar show in full instead of being cut off inside a glass pill
- **Fixed** · Opening a channel or scrolling to the bottom now marks it as read
- **Fixed** · Forum and media channels show an icon instead of a raw type name, and the macOS Settings window no longer cuts off section names
- **Fixed** · Requests that Discord answers with a captcha or a 2FA prompt go through once you solve it, instead of failing with 403
- **Fixed** · Changing one account setting no longer resets the others in the same group (for example "Share my activity" clearing your custom status)
- **Fixed** · Changing account settings actually reaches Discord (the request went out empty), and settings changed on another device are merged in
- **Fixed** · Incoming messages keep their slash command info, and a message reference without a type no longer breaks decoding
- **Fixed** · A failed attachment upload marks the message as failed instead of silently sending it without the file
- **Fixed** · Clicking a link in a message on the Mac opens it again, and invite links open their preview; a click handler on the whole chat swallowed the clicks
- **Fixed** · Counts like “1 use” and “2 attachments” read properly instead of showing “^[2 use](inflect: true)”
- **Fixed** · Messages with thousands of formatted pieces no longer risk running out of stack while they're drawn

### Removed

- **Removed** · Third-party sponsor badges and the telemetry requests behind them
- **Removed** · Donate buttons, the sponsor pop-up and the update check, all of which pointed at the upstream app

---

## Historia etapów

Szczegółowy zapis zrobionych punktów z [ROADMAP.md](ROADMAP.md), po polsku, z tą samą numeracją etapów i punktów. Otwarte punkty tych etapów są w roadmapie.

### ✅ Etap 1: Usunięcie martwych i debugowych zależności (ZAKOŃCZONY)
- [x] **`SwiftPrettyPrint`** (+ 5 pod-zależności: `ColorizeSwift`, `Curry`, `Flatten`, `SHList`, `SwiftParamTest`) — usunięto nieużywane importy i paczkę SPM.
- [x] **`Conditionals`** — usunięto nieużywany import i paczkę SPM.
- [x] **`Loupe`** — usunięto modyfikatory `.debugRender()` / `.debugCompute()` i paczkę SPM.
- [x] **`FLEX`** — usunięto narzędzie Objective-C z `DebugSection.swift` i paczkę SPM.
- [x] **`Yams`** — usunięto z `PaicordLib/Package.swift` wraz z nieużywanym pluginem `GenerateAPIEndpoints`.
- [x] **`swift-snapshot-testing`** (+ `swift-custom-dump`, `swift-issue-reporting`) — usunięto z `Textual/Package.swift`.

---

### ✅ Etap 2: Podniesienie wersji do Swift 6 + iOS/macOS 26 oraz zamiana bibliotek na natywne API Apple (ZAKOŃCZONY)
Dzięki ustawieniu **iOS 26 / macOS 26** oraz **Swift 6**, zyskujemy dostęp do najnowszych wbudowanych funkcji systemowych bez żadnych fallbacków dla starych systemów:
1. **Konfiguracja Projektu i Pakietów:**
   - [x] Ustawienie `MACOSX_DEPLOYMENT_TARGET = 26.0` i `IPHONEOS_DEPLOYMENT_TARGET = 26.0` w `Paicord.xcodeproj` (toolchain Swift 6.2; target aplikacji zostaje w trybie językowym Swift 5 — przejście na tryb Swift 6 przeniesione do Etapu 5).
   - [x] Aktualizacja platform w `PaicordLib/Package.swift` i `Textual/Package.swift`.
   - [x] Usunięcie warunkowych sprawdzeń `#available(iOS 26.0, macOS 26.0, *)` (np. w `LoginView.swift` przy generowaniu zaokrąglonych kodów QR `CIFilter.roundedQRCodeGenerator()`).
2. **`MeshGradient` + `MeshGradientCHeaders` (Zewnętrzny Metal + C Headers) -> Natywny `SwiftUI.MeshGradient`:**
   - [x] Usunięcie paczki `https://github.com/patskovn/MeshGradient`.
   - [x] Przepisanie `Paicord/Common/Login/MeshGradient.swift` na wbudowany w system `SwiftUI.MeshGradient` z płynną animacją (`TimelineView` / `PhaseAnimator`).
3. **`MijickCamera` (`Camera` + `Timer`) -> Natywny `CameraPicker`:**
   - [x] Usunięcie paczki `https://github.com/Mijick/Camera`.
   - [x] Podpięcie istniejącego w projekcie natywnego `CameraPicker.swift` (`UIImagePickerController`) w `InputBar.swift`.
4. **`KeychainAccess` -> Natywny `Security` Framework:**
   - [x] Usunięcie paczki `https://github.com/kishikawakatsumi/KeychainAccess`.
   - [x] Zastąpienie zapisu/odczytu w `TokenStore.swift` lekkim, czystym wrapperem na `SecItemCopyMatching` / `SecItemAdd` / `SecItemUpdate`.
5. **`ColorCube` (Objective-C) -> Natywny `CoreImage` / `CGContext`:**
   - [x] Usunięcie paczki `https://github.com/llsc12/ColorCube`.
   - [x] Zastąpienie ekstrakcji koloru avatara w `ProfilePopoutView.swift`, `DMProfilePanel.swift` i `ProfileView.swift` czystą funkcją w Swift (np. `CIAreaAverage` / szybki sampling pikseli).
6. **`CodeScanner` -> Natywny skaner QR (`VisionKit` / `AVFoundation`):**
   - [x] Usunięcie paczki `https://github.com/twostraws/CodeScanner`.
   - [x] Zastąpienie skanera w `ScanQRSection.swift` natywnym `DataScannerViewController` (`VisionKit`) lub `AVCaptureSession`.
7. **`UInt128` (w `PaicordLib`) -> Natywny `Swift.UInt128`:**
   - [x] Usunięcie paczki `https://github.com/Jitsusama/UInt128.git` z `PaicordLib/Package.swift` — Swift 6 posiada wbudowany typ `UInt128` w bibliotece standardowej.

---

### ✅ Etap 3: Oczyszczenie UI, komponentów pomocniczych i wprowadzenie Liquid Glass (ZAKOŃCZONY)
1. **`VariableBlurView.swift` (Prywatne API `CABackdropLayer` / `CAFilter` w base64) -> Natywne materiały / Liquid Glass:**
   - [x] Zastąpienie hacków opartych na prywatnych klasach QuartzCore natywnymi efektami rozmycia i **Liquid Glass** z iOS/macOS 26 (`.glassEffect()`, `GlassEffectContainer`, natywne materiały SwiftUI).
2. **`Sparkle` (Auto-updater macOS):**
   - [x] Usunięcie paczki `https://github.com/sparkle-project/Sparkle` i powiązanego kodu w `PaicordApp.swift`.
3. **`SwiftUIIntrospect` (`swiftui-introspect`):**
   - [x] Usunięcie paczki `https://github.com/siteline/swiftui-introspect`.
   - [x] Zastąpienie 6 miejsc użycia natywnymi modyfikatorami z macOS/iOS 26 (`.restorationBehavior(.disabled)`, `.toolbarBackgroundVisibility(..., for: .windowToolbar)`, `.onScrollPhaseChange`, natywne przełączanie kart).
4. **`SettingsKit`:**
   - [x] Usunięcie paczki `https://github.com/Aeastr/SettingsKit`.
   - [x] Zastąpienie prostym, natywnym układem `NavigationSplitView` / `Form` (`.formStyle(.grouped)`) w czystym SwiftUI.
5. **`HCaptcha`:**
   - [x] Usunięcie zewnętrznej paczki `https://github.com/llsc12/hcaptcha` i zastąpienie jej czystym `WKWebView` bezpośrednio w `CaptchaSheet.swift`.
6. **`Lottie`:**
   - [x] Usunięcie `lottie-spm` (używanego tylko w `StickersView.swift`) i zastąpienie lekkim natywnym parserem/rendererem wektorowym (`Canvas` + `TimelineView`, wzorowanym na podejściu `rasterlottie` z Serein).

---

### ✅ Etap 4: Eliminacja `SwiftUIX` i głęboka modernizacja architektury (ZAKOŃCZONY)
1. **Usunięcie `SwiftUIX` (`https://github.com/llsc12/SwiftUIX`):**
   - [x] Zamiana `import SwiftUIX` na `import SwiftUI` we wszystkich 69 plikach.
   - [x] Zastąpienie `IntrinsicSizeReader` natywnym modyfikatorem `.onGeometryChange(for: CGSize.self)` (dostępnym natywnie w nowym SwiftUI!).
   - [x] Zastąpienie `@ViewStorage` standardowym `@State` lub `@ObservationIgnored`.
   - [x] Zastąpienie helperów typu `.maxWidth()`, `.minHeight()`, `AppKitOrUIKitViewRepresentable`, `Image(cgImage:)` czystym SwiftUI.
2. **Odchudzenie `Textual` / Markdown i pozostałych paczek (`SwiftEmoji`, `Nuke`, `PaicordLib`):**
   - [x] Usunięcie `swift-concurrency-extras` oraz `swiftui-math` z `Textual/Package.swift` (0 zewnętrznych zależności w `Textual`!).
   - [x] Usunięcie `SwiftEmoji` / `SwiftEmojiIndex` (`https://github.com/Aeastr/SwiftEmoji`) — kategoryzacja, wyszukiwanie i indeksowanie emoji oparte bezpośrednio na natywnym `DiscordEmojiNameIndex` (`DiscordEmojiNames.json`) bez duplikacji bazy.
   - [x] Usunięcie `Nuke` / `NukeUI` (`https://github.com/kean/Nuke.git`) — zastąpienie lekkim, natywnym `actor ImagePipeline` (`URLSession` + `URLCache` + `NSCache` + `ImageIO` + współdzielony `AnimatedImageFrameSource`).

---

### ⏳ Etap 5: Optymalizacja Architektury, Sieci i Rebranding do Aicord
1. **Strict Concurrency & Porządki w Store'ach (Swift 6):**
   - [x] Oznaczenie Store'ów (`GatewayStore`, `GuildStore`, `ChannelStore`, `CurrentUserStore` itd.) jako `@MainActor` i usunięcie zbędnych bloków `Task { @MainActor in }` oraz komunikacji przez `NotificationCenter`.
   - [x] Przełączenie targetu aplikacji na `SWIFT_VERSION = 6.0` (build macOS + iOS bez błędów i bez ostrzeżeń współbieżności). Znane blokery: statyczne mutowalne stany (`PaicordAppState.instances`/`sharedEphemeral`, `transcriptCache`/`waveformCache` w `Attachments.swift`, `defaultGradientMask` w `VariableBlurView.swift`, `ShellView`), typy non-Sendable w `DownloadButton.swift`, `Sending 'self'` w `Task { @MainActor in }` Store'ów. Nie maskować tego przez `@unchecked Sendable`.
2. **Odchudzenie Logowania, Zasobów i `Textual`:**
   - [x] Wyłączenie domyślnego przechwytywania `stdout`/`stderr` w `StdOutInterceptor.swift` (trzymającego logi w tablicy w RAM-ie) na rzecz lekkiego, natywnego `os.Logger` (`OSLog`).
   - [x] Leniwe ładowanie (lazy loading) i deduplikacja słownika emoji (`DiscordEmojiNames.json`).
   - [x] Zastąpienie zasobu `prism-bundle.js` i `JavaScriptCore` (`JSContext`) w `Textual` (`CodeTokenizer.swift`) lekkim, natywnym tokenizerem składni w czystym Swifcie (bez silnika JS w tle).
3. **Migracja warstwy sieciowej `PaicordLib` na natywne API Apple:**
   - [x] Zastąpienie ciężkiego, serwerowego stosu `SwiftNIO` (`swift-nio`, `async-http-client`, `swift-websocket`, `multipart-kit`, `swift-crypto`) natywnym `URLSession` (`URLSessionWebSocketTask`, HTTP/3) oraz systemowym `CryptoKit`.
   - [x] Przeniesienie testów jednostkowych `DiscordBMTests` z `NIOCore`/`NIOHTTP1`/`swift-atomics` na natywne typy (`HTTPHeaders`, `Data`, `Synchronization.Atomic`) — 83 testy przechodzą. Usunięte: `IntegrationTests` (wymagały bota i serwera testowego autora DiscordBM), `DecompressionTests` (testowały nieistniejący już dekompresor zlib) i martwy test `DiscordCache`.
4. **Rebranding `Paicord` → `Aicord`:**
   - [x] Usunięcie zewnętrznych odznak sponsorów/telemetrii w `ExternalBadgeStore.swift`.
   - [x] Zmiana identyfikatora Bundle ID (`net.smigi.aicord`).
4. **Rebranding `Paicord` → `Aicord` (dokończenie):**
   - [x] Target, schematy (`Aicord`, `Aicord Release`) i produkt `Aicord.app`, katalogi `Aicord/` i `AicordKit/`, `Aicord.xcodeproj` i `Aicord.xcworkspace`; nazwa w menu i Docku na macOS. Identyfikator `net.smigi.aicord`, pęk kluczy, cache, klucze `Paicord.*` w `UserDefaults` i schemat `paicord://` zostają, więc logowanie i ustawienia przetrwały. Szczegóły: [SLIM_NOTES](https://github.com/lakafior/Aicord/blob/efa23601c9df2f55bed5f99ca5902f61bf246732/docs/SLIM_NOTES.md).

---

### 🔜 Etap 6: Tożsamość Aicord, poprawki i dokumentacja
1. **Ikona aplikacji:**
   - [x] Nowa ikona `Paicord/Resources/AppIcon.icon` z Icon Composer: uproszczone płaskie dymki w pomarańczu w stylu Claude, każdy element jako osobna warstwa Liquid Glass, kremowe tło w trybie jasnym i grafitowe w ciemnym. Zastępuje `AppIcon.appiconset`; `AppIcon.imageset` (ekran łączenia) dostał render nowej ikony.
2. **Poprawki błędów:**
   - [x] fix: wejście na kanał i przeczytanie nowych wiadomości nie oznacza ich jako przeczytane. `ChatView` wysyła ack przy wejściu na kanał, po przewinięciu na dół i po powrocie do aplikacji; pozycja `nil` (widok na dolnej kotwicy) liczy się jako „na dole”.
3. **README:**
   - [x] Powód forka: blokada PR-ów tworzonych ze wsparciem AI w głównym repozytorium.
   - [x] Lista zmian względem oryginalnego kodu (podsumowanie Etapów 1–5).
   - [x] Usunięcie linków do pobrania oryginalnej aplikacji.
   - [x] Przebudowa README od nowa w nowoczesnej formie.
4. **Porządek w dokumentacji** (po scaleniu sesji, które teraz zmieniają ROADMAP i README, żeby nie było konfliktów):
   - [x] `ROADMAP.md`: tylko to, co jeszcze do zrobienia. Odhaczone punkty wychodzą z niego do `SHIPPED.md`.
   - [x] `SHIPPED.md`: obecna lista „New & fixed” z README, po wersji lub dacie, razem z historią zrobionych etapów przeniesioną z ROADMAP.
   - [x] `README.md`: tylko najciekawsze rzeczy jako krótkie zajawki, zrzuty ekranu z iPhone'a i Maca, link do pełnej listy w `SHIPPED.md`. Sekcje Building, Contributing i Credits zostają.
   - [x] Notatki z sesji ([VOICE_NOTES](https://github.com/lakafior/Aicord/blob/efa23601c9df2f55bed5f99ca5902f61bf246732/docs/VOICE_NOTES.md), [MESSAGES_NOTES](https://github.com/lakafior/Aicord/blob/efa23601c9df2f55bed5f99ca5902f61bf246732/docs/MESSAGES_NOTES.md)) do katalogu `docs/`, a otwarte testy z nich jako punkty w ROADMAP.
   - [x] Przed publikacją (2.11): `SHIPPED.md` → `CHANGELOG.md`, katalog `docs/` usunięty (linki prowadzą do notatek w historii gita), nowy `ARCHITECTURE.md` z mapą kodu i decyzjami, w `CONTRIBUTING.md` test voice z drugą osobą i wydania (workflowy, sekrety). Notatki z sesji idą odtąd do opisu PR albo do ignorowanego `notes/`, nie do repo.
   - [x] Zrzuty ekranu do README (2.11): zamiast prawdziwego konta tryb demo w buildzie Debug (`-AicordDemo YES`, zmyślony serwer, ludzie i rozmowy w `Aicord/Demo/`, gateway odtwarzany przez `GatewayReplaySource`), skrypt `scripts/screenshots.sh` robi zrzuty z iPhone'a i Maca w jasnym i ciemnym motywie; galeria na górze Highlights podmienia się z motywem czytającego. Ustawienia prawdziwego konta odkładane na czas demo i przywracane przy zamknięciu.

---

### ⏳ Etap 8: Odświeżenie UI
Przed pracą nad voice. Plan zaakceptowany 30.10.2026.
1. **Poprawki (zrobione):**
   - [x] fix: aplikacja na macOS padała kilka sekund po załadowaniu. Kolumna czatu i lista członków (`.inspector` w kolumnie detali `NavigationSplitView`) przepychały się minimalnymi szerokościami w pętli, aż AppKit rzucał wyjątek o wyczerpaniu przebiegów Update Constraints. Czat i lista członków mają stałą minimalną szerokość, okno startuje w rozmiarze 1280×800 i ma minimum 960×540. Przeniesienie `.inspector` na sam split view też usuwa crash, ale wtedy `LazyVStack` listy członków się nie rysuje.
   - [x] Usunięcie `UIDesignRequiresCompatibility` z `Info.plist`: flaga kazała iOS 26 rysować aplikację w starym stylu, bez Liquid Glass w systemowych paskach, zakładkach i arkuszach. Do przejrzenia po zalogowaniu, czy własne tła i materiały nie gryzą się z systemowym szkłem.
   - [x] fix: lista członków startowała z pozycją przewinięcia 0 przy kotwicy `.bottom`, więc mogła uciec poza widok.
   - [x] Nagłówek kanału bez szklanej pigułki: na iOS strzałka wstecz zostaje sama, a ikona i nazwa kanału są tytułem na środku paska (skracane wielokropkiem, gdy brakuje miejsca). Na macOS nazwa serwera i kanału to zwykłe tytuły paska okna. Do sprawdzenia zrzutem na iOS.
2. **Nawigacja na iPhonie:**
   - [x] Usunięcie zakładki Powiadomienia (pokazuje tylko napis zastępczy, nie pobiera danych).
   - [x] Ustawienia jako zakładka skrajnie po prawej (bez przycisku „Done”, start na liście kategorii); zębatka znika z Profilu.
   - [x] Zakładki na nowym API `Tab` bez wymuszonego tła paska, więc pasek zakładek jest systemowym Liquid Glass; `TabView` nie siedzi już w `NavigationStack` (Home ma własny).
   - [x] Lista serwerów i lista kanałów na iPhonie przewijają się pod paskiem zakładek: lista serwerów to zwykły `ScrollView` z `.scrollEdgeEffectStyle(.soft)` zamiast własnej maski z zanikaniem (na macOS maska zostaje), a tło listy kanałów z zaokrąglonym rogiem sięga do dolnej krawędzi ekranu.
   - [x] Nowy układ zakładek na iPhonie: Home (tylko serwery), Messages, Search, Settings. Zakładka Profil usunięta: status, custom status, rich presence i „Konto od” są na stronie „Profile & Status” pod kartą profilu na górze Ustawień (jak karta Apple Account), konta w „My Account”, edycja w „Profiles”. Na macOS popover profilu zostaje.
   - [x] Messages: rozmowy prywatne i grupowe od najnowszych (nieprzeczytane, wzmianki, wyszukiwanie), znajomi (oczekujące, online z aktywnością, offline), nowa wiadomość z wyborem znajomego (`createDm`). Otwarcie rozmowy odznacza serwer, a powrót na Home przywraca ostatni serwer; ikonka DM zniknęła z listy serwerów na iPhonie.
   - [x] Inbox jako przełącznik „Mentions” w Messages zamiast osobnej zakładki: wzmianki i odpowiedzi ze wszystkich serwerów (nowy `getRecentMentions` w PaicordLib), z serwerem i kanałem, kropką nieprzeczytanych, filtrami „tylko odpowiedzi” i „bez @everyone/@here”, „Mark All as Read” i doładowywaniem starszych. Znajomi przeniesieni do arkusza pod przyciskiem w rogu (plakietka z zaproszeniami). Plakietka na zakładce Messages liczy nieprzeczytane DM-y; wzmianki z serwerów zostają w liście, bo potrafią iść w tysiące.
   - [x] Search jako własna funkcja, zakładka przed Ustawieniami: jedno pole szuka serwerów, kanałów, osób i wiadomości. Stuknięcie w serwer, kanał lub osobę zamienia je w token filtra (zawęża następne wyniki), strzałka otwiera. Serwery, kanały i osoby lokalnie i od razu (osoby na serwerze dociągane przez gateway op 8), wiadomości przez nowe `searchGuildMessages` / `searchChannelMessages` w PaicordLib z filtrem „zawiera” (link, obraz, plik…). Wiadomości wymagają serwera, kanału albo osoby z DM. Przy okazji: wartości w zapytaniach URL są poprawnie escapowane (`&`, `=`, `+`, `#`).
   - [x] Search: stuknięcie w wynik wiadomości otwiera kanał przewinięty do tej wiadomości i podświetla ją (gdy nie jest wczytana, czat wczytuje wiadomości wokół niej, a strzałka w dół wraca do najnowszych). Daty od–do jako `min_id`/`max_id` w zapytaniu do Discorda i regex po stronie aplikacji na wczytanych wynikach („Dates and Regex…” w menu filtrów i nad wynikami). Sprawdzone na NAScin na iOS i macOS. Szczegóły w [MESSAGES_NOTES](https://github.com/lakafior/Aicord/blob/efa23601c9df2f55bed5f99ca5902f61bf246732/docs/MESSAGES_NOTES.md).
   - [x] Zaproszenia do znajomych: Messages → Friends ma zakładki Friends / Incoming / Sent z akceptacją, ignorowaniem przychodzących i anulowaniem wysłanych (za potwierdzeniem). Badge liczy przychodzące bez zignorowanych i oznaczonych jako spam; lista i badge zmieniają się na żywo z `RELATIONSHIP_ADD/UPDATE/REMOVE`. Prawdziwe konto nie ma zaproszeń: wygląd i ścieżka błędu sprawdzone na lokalnych danych testowych, prawdziwa akceptacja do sprawdzenia przez użytkownika.
   - [x] Foldery „Message Requests” i „Spam” w Messages (na Macu i iPadzie skróty nad listą DM-ów): podgląd pierwszej wiadomości, Accept / Ignore / Reject dla próśb, Not Spam / Delete dla spamu, Reject All / Delete All. W rozmowie z prośbą lub spamem zamiast pola wiadomości jest pasek z tymi wyborami. Nowe endpointy `acceptMessageRequest`, `rejectMessageRequest`, `batchRejectMessageRequests`, `getMessageRequestSupplementalData` w PaicordLib; `CurrentUserStore` obsługuje Channel Update kanałów prywatnych. Spam (2 prawdziwe wiadomości) tylko oglądany; akcje sprawdzone na lokalnych danych testowych (404 od Discorda na fałszywym kanale), prawdziwe do sprawdzenia przez użytkownika.
3. **Profil:**
   - [x] Działający wybór statusu (online, zaraz wracam, nie przeszkadzać, niewidoczny) przez `setPresence` i `modifyUserSettingsProto`; ten sam `ProfileButtonPopout` w arkuszu na iOS i w popoverze `ProfileBar` na macOS. Przy okazji naprawione: `modifyUserSettingsProto` w PaicordLib nie wysyłał treści zmiany, a `SettingsStore` ignorował częściowe aktualizacje ustawień z innych klientów.
   - [x] Podgląd i edycja custom statusu (emoji i tekst, „wyczyść po”). Czyszczenie zapisuje status z czasem wygaśnięcia „teraz”, bo serwer scala częściowe ustawienia i pusta wiadomość nie usunęłaby starego statusu. Emoji z serwera da się zachować, ale nie wybrać (pole przyjmuje emoji z klawiatury).
   - [x] „Konto od” (data z identyfikatora użytkownika) w zakładce Profil i w okienku profilu.
   - [x] Konta: lista z przełączaniem, „Dodaj konto”, „Wyloguj” (z potwierdzeniem; usuwa konto z pęku kluczy, token po stronie Discorda zostaje ważny).
   - [x] „Edytuj profil” jako link do `discord.com/settings/profiles` zamiast wyłączonego przycisku. Do sprawdzenia, czy Discord otwiera pod tym adresem właściwą stronę.
   - [x] Zakładka Profil jako natywna lista zamiast pustego ekranu: nagłówek (baner, awatar, nazwa, zaimki, odznaki) z dymkiem custom statusu, pod nim wybór statusu, „O mnie”, aktywność, połączone konta, „Konto od” i konta. Arkusz pod przyciskiem w rogu przestaje być potrzebny na iOS; popover na macOS zostaje.
   - [x] Własna aktywność (rich presence) jak w Serein `custom-rpc` / Vencord CustomRPC: typ (gra, słucha, ogląda, transmituje, rywalizuje), nazwa, dwie linie tekstu, ID aplikacji Discorda i obrazki (klucze zasobów albo adresy HTTPS), czas (od startu, odliczanie, od północy), rozmiar drużyny, dwa przyciski z linkami. Podgląd karty przed zastosowaniem, „Zastosuj” i „Zatrzymaj”. Aktywność idzie obok custom statusu w `setPresence` (gateway op 3) i wraca po ponownym połączeniu. Na iOS działa tylko, gdy aplikacja jest otwarta (w tle gateway się rozłącza); na macOS bez ograniczeń. Embedded App SDK z dokumentacji Discorda dotyczy aplikacji uruchamianych wewnątrz Discorda, więc tu się nie przyda.
   - [x] Przełącznik „Udostępniaj moją aktywność” (`status.showCurrentGame` w ustawieniach proto).
     Sekcje profilu (`CustomStatusRow`, `StatusSection`, `ActivitySection`, `AccountInfoSection`, `AccountsSection` w `ProfileBar.swift`) są wspólne dla zakładki na iPhonie i popovera na macOS. Rich presence: pola zapisywane per konto w `UserDefaults`, obrazki z linków idą przez nowy endpoint `createApplicationExternalAssets` w PaicordLib (`mp:` ścieżki), przyciski kodowane tak, jak oczekuje gateway kont użytkowników (`buttons` jako etykiety plus `metadata.button_urls`). Do sprawdzenia na żywo z prawdziwym ID aplikacji.
   - [x] ID aplikacji Discorda jako ustawienie w „My Account” (wspólne dla rich presence i przyszłych funkcji) ze sprawdzeniem przez publiczny `GET /applications/{id}/rpc` (nowy `getApplicationRPC` w PaicordLib, bez tokenu); po sprawdzeniu widać nazwę aplikacji. Przy okazji poprawiony adres `getPartialApplication` (`applications/{id}/public`, wcześniej 404).
   - [x] Natywna edycja profilu w Ustawienia → Profiles (i pod „Edit Profile”): profil główny (nazwa wyświetlana, zaimki, „O mnie”, awatar z `PhotosPicker` przycinany do 512 px) z podglądem, oraz profile per serwer (pseudonim, zaimki). W PaicordLib payloady `ModifyCurrentUser` i `ModifyCurrentMember` na pola kont użytkowników, z rozróżnieniem „nie wysyłaj” i `null`. Przetestowane na koncie: zaimki i pseudonim zapisane i przywrócone.
   - [x] fix: po rozwiązaniu captchy lub potwierdzeniu 2FA PaicordLib ponawiał żądanie z nagłówkami odpowiedzi Discorda zamiast z nagłówkami żądania, więc Discord zwracał 403. Dotyczyło też zwykłych ponowień po limicie zapytań.
   - [x] Połączone konta w Ustawienia → Connections: każde połączenie jako osobna sekcja z kafelkiem usługi (inicjał w kolorze marki), nazwą konta, nazwą usługi i znaczkiem weryfikacji; ostrzeżenie przy wygasłym (`revoked`). Przełączniki „Display on Profile” (`visibility`), „Display Details on Profile” (`metadata_visibility`, tylko gdy są metadane) i „Display as Status” (`show_activity`, dla Spotify, Xbox, PlayStation, Crunchyroll, Amazon Music, League of Legends i Riot Games) zmieniają się od razu i wracają do poprzedniej wartości, jeśli serwer odrzuci zmianę. „Remove” za potwierdzeniem. Nowe połączenie dodaje się przez discord.com/settings/connections otwierane w przeglądarce. Nowe endpointy `modifyOwnConnection` (`PATCH /users/@me/connections/{type}/{id}`) i `deleteOwnConnection` (`DELETE …`), payload `ModifyConnection`, pola `metadata`/`metadata_visibility` w `DiscordUser.Connection`; poprawione surowe wartości `Connection.Service` (były nazwami wyświetlanymi, np. `"GitHub"`, więc żadne prawdziwe połączenie się nie rozpoznawało) i dodane brakujące typy. Konto testowe nie ma połączeń: pusta lista sprawdzona na prawdziwym koncie, wygląd, przełącznik (404 i cofnięcie) oraz okno usuwania (anulowane) na tymczasowo wstrzykniętych danych.
   - [x] ~~Awatar, baner i „O mnie” per serwer~~: odrzucone. Wymagają Nitro, mało kto z nich skorzysta; payload już je obsługuje, więc da się je dopisać, gdyby były potrzebne.
4. **Ustawienia:**
   - [x] Sekcja „Paicord” → „O Aicord”: wersja, build, licencja GPL-3, link do repozytorium; bez „Made with ❤️ by llsc12”, naklejki z CDN Discorda i przycisku Donate. Na dole dopisek, że to fork Paicorda od llsc12.
   - [x] Moje konto: nagłówek z awatarem, e-mail (zamaskowany, odkrywany stuknięciem), 2FA, Nitro, „Konto od”, ID użytkownika do skopiowania; ta sama sekcja kont co w Profilu i sekcja aplikacji Discorda (Scan QR na iOS zostaje). Przełączanie kont resetuje też stan okien, jak w menu „Account”.
   - [x] Skróty klawiszowe: lista istniejących skrótów w stylu klawiszy (aplikacja, czat, przeglądarka multimediów); na macOS dodatkowo ⇧↩ i esc w czacie.
   - [x] Debug: bez przycisku podglądu okna sponsora.
   - [x] Puste sekcje („Coming Soon”) zostają jako miejsca na przyszłe ustawienia. Zostały już tylko Language i Voice & Video.
   - [x] Content & Social: media wrażliwe oraz przemoc (pokaż, rozmyj, zablokuj; osobno DM od znajomych, DM od innych, serwery), filtry słów (wulgaryzmy, treści seksualne, obelgi), filtr spamu w DM, DM od członków serwerów i prośby o wiadomość dla nowych serwerów, kto może zaprosić do znajomych. Wszystko w ustawieniach proto (`textAndImages`, `privacy`), wartości domyślne według docs.discord.food.
   - [x] fix: Discord zastępuje całą grupę ustawień proto, którą dostaje (`privacy`, `status`, `textAndImages`…), zamiast scalać pola. `patchUserSettings` wysyłał same zmienione pola, więc kasował resztę grupy (np. zmiana „Share My Activity” czyściła custom status). Teraz zmiana idzie na pełnej lokalnej kopii, a wysyłane są całe zmienione grupy; da się też zapisać `false` i zero.
   - [x] Media wrażliwe w Aicordzie: flagi skanu Discorda w PaicordLib (`Attachment.Flag` `containsExplicitMedia`, `containsGoreContent` itd., nowe `Embed.flags`), a w wiadomości rozmycie z „Show” albo blokada z notką, zależnie od ustawień i pochodzenia wiadomości (DM od znajomego, DM od innej osoby, serwer; własne wiadomości bez filtra). Nie przetestowane na prawdziwym oznaczonym obrazku; tabele flag pochodzą ze streszczenia docs.discord.food.
   - [x] Filtr słów w Aicordzie („Word Filter in Aicord”, lokalnie, nie na koncie): listy LDNOOBW (CC BY 4.0, 25 języków w `Resources/WordLists`, podziękowanie w „O Aicord”) plus własne słowa. Całe słowa bez wielkości liter i znaków diakrytycznych, frazy, podciągi dla japońskiego, chińskiego i tajskiego. Zakres: DM od osób spoza znajomych albo wszystko. Trafiona wiadomość zwija się do „Hidden by your word filter · Show”.
   - [x] Filtr słów także w cytatach odpowiedzi, we wzmiankach (Messages → Mentions) i w wynikach Search: zamiast tekstu „Hidden by your word filter”.
   - [x] ~~Odmiana w filtrze słów~~ i ~~filtry słów z konta Discorda w Aicordzie~~: odrzucone. Dopasowanie po początku słowa daje fałszywe trafienia, a na braki jest pole „Your Own Words”; listy Discorda nie znamy, a lista społeczności spełnia tę rolę.
   - [x] Data & Privacy: prywatność aktywności (udostępnianie aktywności, domyślne udostępnianie w nowych serwerach z polem v1 i v2, dołączanie bez prośby dla znajomych i osób z kanału głosowego, ostatnie gry na profilu), użycie danych (misje z danymi zewnętrznymi, wykrywanie czytnika ekranu, pomoc filtrowi spamu) w ustawieniach proto (`privacy`, `status`). Zgody „usage_statistics” i „personalization” przez REST `/users/@me/consent`, stan ostatniej prośby o dane i przycisk „Request a Copy of Your Data” przez `/users/@me/harvest` (nowe endpointy i modele w PaicordLib). Zapis sprawdzony w symulatorze z ponownym uruchomieniem; samej prośby o dane nie wysyłano z prawdziwego konta.
   - [x] Data & Privacy: pominięte świadomie synchronizacja kontaktów, wykrywanie kont Steam/Blizzard, drops i ustawienia Game SDK. Wyjątki per serwer przeniesione do „Ustawień serwera” (część 6).
   - [x] Usunięcie sekcji Family Centre (kontrola rodzicielska Discorda: łączenie konta nastolatka z kontem rodzica i cotygodniowe raporty aktywności). Rodzic i tak użyje oficjalnej aplikacji, a funkcja wymaga słabo opisanych endpointów na kontach dzieci, więc w Aicordzie jej nie będzie.
   - [x] Usunięcie sekcji Clips (nagrywanie fragmentów gier w aplikacji desktopowej Discorda); Aicord nie nagrywa gier, więc nie ma tu czego ustawiać.
   - [x] Scan QR Code na iOS: kamera na cały ekran zamiast okienka w wierszu formularza, z ramką celownika i podpowiedzią, ciemny ekran bez paska zakładek. Po zeskanowaniu niepasującego kodu skaner startuje od nowa (wcześniej stawał), a bez zgody na kamerę jest ekran z „Open Settings” zamiast czarnego tła. Sprawdzone na iPhonie: cały flow od zeskanowania do zalogowania.
   - [x] Grupy w Ustawieniach: „User Settings” nazywa się „Discord Settings” (wszystko zapisuje się na koncie Discorda), a „App Settings” to „Aicord Settings” (ustawienia samej aplikacji). Osobna grupa „Aicord” zniknęła, „About Aicord” jest na dole „Aicord Settings”.
   - [x] Authorised Apps: lista aplikacji OAuth2 z dostępem do konta (boty, strony logujące przez Discorda) z ikoną, nazwą, znaczkiem „Bot”, opisem i uprawnieniami opisanymi zwykłymi słowami (nieznane zakresy pod surową nazwą). Cofanie dostępu („Deauthorise”: przesunięcie na iOS, menu kontekstowe) za potwierdzeniem. Nowe endpointy `listOAuth2Tokens` (`GET /oauth2/tokens`) i `revokeOAuth2Token` (`DELETE /oauth2/tokens/{id}`) oraz model `OAuth2Authorization` w PaicordLib. Lista sprawdzona w symulatorze na prawdziwym koncie; okno potwierdzenia otwarte i anulowane, żadnej aplikacji nie cofnięto.
   - [x] ~~Authorised Apps: ujawnienia (`disclosures`), historia upoważnień jednej aplikacji, linki do regulaminu i polityki prywatności~~: odrzucone, lista z odbieraniem dostępu wystarczy.
   - [x] Devices: lista sesji, na których konto jest zalogowane (system z ikoną, klient, przybliżona lokalizacja, „Last used …” względnie), od ostatnio używanej. Bieżąca sesja Aicorda osobno jako „This Device”, rozpoznana po `auth_session_id_hash` z READY (i `AUTH_SESSION_CHANGE`), bez możliwości wylogowania stąd. Wylogowanie pojedynczego urządzenia (przesunięcie na iOS, menu kontekstowe) i „Log Out All Known Devices” za potwierdzeniem; ewentualne MFA obsługuje istniejące ponowienie z `X-Discord-MFA-Authorization`. Endpointy `getAuthSessions`/`logoutAuthSessions` już były w PaicordLib; doszło pole `auth_session_id_hash` w `Gateway.Ready` i `AuthSessionChange`. Lista sprawdzona w symulatorze na prawdziwym koncie; żadnej sesji nie wylogowano.
   - [x] Appearance: jedna sekcja zamiast Theming, Appearance i pustej Accessibility. Wygląd Light / Dark / Automatic (to trzy wbudowane motywy, więc zapisany wybór zostaje; kolor schematu ustawiany też na oknie, bo `preferredColorScheme(nil)` nie zawsze cofa wymuszony), kolor akcentu (kolor motywu, osiem gotowych i dowolny z próbnika „Custom Color”; zmienia akcent, główne przyciski i ikony w Ustawieniach) z przełącznikiem „Accent on Tab Bar and Icons” (zaznaczona karta, przyciski paska narzędzi, ikony paska wpisywania zamiast szarości), własne motywy JSON na osobnej stronie. Tekst: rozmiar przez Dynamic Type albo systemowy, krój System / Rounded / Serif / Monospaced (`fontDesign`, działa z semantycznymi stylami). Ruch: własne „Reduce Motion” razem z systemowym (bez animacji SwiftUI w całej aplikacji, nieruchome naklejki) i „Animate New Messages” (dawne „Animate Chat Messages”: nowe i wysyłane wiadomości wsuwają się zamiast pojawiać od razu). Z konta Discorda (`textAndImages`): animowane emoji, autoodtwarzanie GIF-ów (wyłączone: pierwsza klatka z plakietką GIF, odtwarzanie w podglądzie albo po najechaniu na Macu), animacja naklejek Always / On Interaction / Never i plakietka ALT z opisem obrazu. „Display zoom” pominięty: na iOS robiłby to samo co rozmiar tekstu. Klucze `UserDefaults` pod `Paicord.Appearance.*`. Przy okazji naprawiony odczyt kolorów z JSON (`Scanner` stawał na „#” i każdy kolor wychodził przezroczysty), przez co importowane motywy nie mogły działać.
   - [x] Chat, etap 1: ustawienia z konta Discorda (`textAndImages`), działające też w oficjalnych aplikacjach. „Show Reactions” (`renderReactions`), „Show Link Previews” (`renderEmbeds`: bez embedów, a link z samym obrazkiem znów widać jako tekst), „Show Uploaded Images and Videos” (`inlineAttachmentMedia`: obrazy i filmy jako wiersze plików z ikoną, otwierane w przeglądarce multimediów), „Show Media from Links” (`inlineEmbedMedia`: bez embedów typu image / gifv / video). „Show Spoilers” On Tap / On Servers I Moderate (uprawnienie Manage Messages) / Always (`renderSpoilers`) dla `||tekstu||` i załączników-spoilerów (flaga `isSpoiler` albo nazwa `SPOILER_…`), które wcześniej nie były zakryte wcale; zakrywa je ta sama zasłona co wrażliwe media. „Convert Emoticons to Emoji” (`convertEmoticons`, domyślnie włączone jak w Discordzie): przy wysyłaniu i edycji `:)` → 🙂, `<3` → ❤️ itd., tylko osobne słowa, nigdy w kodzie ani w linkach. Przy okazji: odpowiedź serwera albo echo z gatewaya po starszym zapisie ustawień nie cofa już nowszej zmiany (szybkie przełączanie kilku przełączników gubiło część z nich).
   - [x] Chat, etap 2: picker emoji (pole wiadomości i reakcje, iOS i macOS) pokazuje tylko to, czego konto może użyć. Bez Nitro: emoji Unicode i nieanimowane emoji serwera, na którym jesteś (w DM same Unicode). Emoji ograniczone do ról, których nie masz, znikają zawsze, także z Nitro. Serwer, na którym jesteś, jest pierwszy na liście. Lokalny przełącznik „Show Emoji That Need Nitro” (`Paicord.Chat.ShowsNitroEmoji`, widoczny tylko bez Nitro) pokazuje resztę wyszarzoną, z kłódką i podpisem „Requires Nitro”; nie da się ich wybrać, bo Discord i tak by je odrzucił. To samo dotyczy ulubionych, często używanych i wyszukiwania.
   - [x] Chat, etap 3: „Show Hidden Channels” (lokalnie, `Paicord.Chat.ShowsHiddenChannels`, jak ShowHiddenChannels z Vencorda). Kanały serwera bez uprawnienia View Channel (i kategorie z samymi takimi kanałami) pojawiają się na liście wyszarzone, z kłódką i bez wskaźników nieprzeczytanych. Stuknięcie otwiera arkusz (na Macu popover) z nazwą, tematem i tym, kto ma dostęp: role z nakładką pozwalającą widzieć kanał (bez @everyone, w kolorach ról) i liczba osób dodanych z nazwy, albo „osoby ze specjalnymi uprawnieniami”, gdy dostęp daje np. Administrator. Wszystko z danych, które gateway już przysyła; wiadomości nie da się czytać. Sprawdzone na FashionReps, Laczowice i KravaSign.
   - [x] Chat, etap 4: „Message Logging” (lokalnie, domyślnie wyłączone, wzorowane na message-delete-protector z Serein). „Keep Deleted Messages” (`Paicord.Chat.KeepsDeletedMessages`): cudza wiadomość usunięta, gdy była wczytana (także usuwanie wielu naraz), zostaje w czacie z czerwonym tłem i paskiem, etykietą „Deleted” i przyciskiem „Hide”; menu kontekstowe ma wtedy tylko „Copy Text” i „Hide Deleted Message”. Twoje własne usunięcia znikają jak zwykle. „Keep Edit History” (`Paicord.Chat.KeepsEditHistory`): poprzednia treść edytowanej wiadomości przekreślona pod nią, od najstarszej. Oba trzymane tylko w pamięci `ChannelStore` (nic na dysku), znikają po zamknięciu aplikacji, a wyłączenie przełącznika od razu czyści je we wszystkich otwartych kanałach. Przy okazji: „Edit Message” w menu wiadomości na iOS nic nie robiło (pusta akcja), teraz otwiera edycję jak na Macu.
   - [x] Chat, etap 5: „Message Display” Cozy / Compact (`messageDisplayCompact`, z konta Discorda, jak w oficjalnych aplikacjach). Compact: bez awatarów, godzina w kolumnie awatara (pełna data w podpowiedzi), nick i treść w jednej linii, kolejne wiadomości z grupy bez nicku i z ukrytą godziną, mniejsze odstępy między grupami; odpowiedzi, „(edited)”, historia edycji i usunięte wiadomości działają jak w Cozy. Sekcja Chat jest tym samym gotowa; Voice & Video zostaje na osobny etap.
   - [x] Notifications: lokalne powiadomienia z gatewaya (`NotificationStore`, `UNUserNotificationCenter`), bez serwera push. Na macOS działają w tle; na iOS gdy Aicord jest otwarty i ok. 30 s po wyjściu (`beginBackgroundTask`), potem iOS usypia aplikację. Na górze sekcji status zgody, „Allow Notifications”, „Open Settings” i „Send Test Notification”. Alerts: włącznik, „Show While Using Aicord”, podgląd (imię i treść / samo imię / ukryty), dźwięk, badge na ikonie (wyłączony / nieprzeczytane DM / DM i wzmianki, bez wyciszonych). Direct Messages: Everyone / Friends / Only Selected People / Everyone Except z listą osób (przyjaciele i DM), lokalnie; DM wyciszone w Discordzie zawsze milczą. Servers: reguły Discorda (`user_guild_settings`: poziom kanału, kategorii, serwera i domyślny serwera, `suppress_everyone`/`suppress_roles`, wyciszenia z czasem końca; wyciszone przepuszczają tylko wzmianki o Tobie i Twoich rolach), do tego „Only Selected” (lokalna biała lista serwerów i kanałów) albo „All Except” (czarna lista = poziom „Nothing” zapisany na koncie przez nowe `modifyUserGuildSettings`, `PATCH /users/@me/guilds/{id}/settings`, z zapamiętaniem poprzedniego poziomu do przywrócenia). Przełączniki @everyone/@here i wzmianek ról, słowa kluczowe działające jak wzmianka. Quiet: godziny ciszy i status „Nie przeszkadzać” (powiadomienie trafia do listy bez banera i dźwięku). Other: zaproszenia do znajomych. Pomijane: własne wiadomości, `@silent`, zablokowani, filtr słów, kanał, który właśnie oglądasz. Akcje „Reply” i „Mark as Read”, stuknięcie otwiera kanał (na iPhonie także z karty Settings), przeczytanie kanału zdejmuje jego powiadomienia. `UserGuildSettingsStore` obsługuje teraz `USER_GUILD_SETTINGS_UPDATE`, a `ReadStateStore` liczy nowe wiadomości w DM (badge Messages nie rósł na żywo). Klucze `Paicord.Notifications.*`. Sprawdzone w symulatorze: zgoda, testowe i prawdziwe powiadomienie z serwera, listy. Nie sprawdzone: zapis „Nothing” na koncie (wymaga zgody), akcje Reply/Mark as Read i stuknięcie w prawdziwe powiadomienie, macOS poza buildem.
   - [x] Advanced zamiast pustej strony, a osobna sekcja Debug usunięta (z nią przycisk „Force fallback account switcher”). „Developer Mode” (`appearance.developerMode` z konta Discorda): „Copy Message ID” i „Copy Author ID” już od niego zależały, teraz też „Copy User ID” i „Copy Server ID”, które wcześniej były zawsze widoczne. Storage: rozmiar cache obrazków liczony z plików na dysku (`URLCache.currentDiskUsage` po czyszczeniu dalej podaje stary rozmiar) i „Clear Cache” (dysk i pamięć). Diagnostics: „View Logs” przeniesione z Debug i „Share Logs” jako tekst. Language zostaje na później.
5. **Pozostałości po Paicordzie poza Ustawieniami:**
   - [x] Usunięcie `SponsorSheet` (samo wyskakuje po 2 dniach z linkiem do sponsorowania llsc12).
   - [x] Usunięcie `UpdateCheck` i `SUFeedURL` (czyta kanał wydań llsc12, więc proponowałby pobranie oryginalnego Paicorda); razem z resztą kluczy Sparkle w `Info.plist`.
   - [x] „Aicord” zamiast „Paicord” na ekranie łączenia (bez „SwiftUI ftw”), w tekście przy kodzie QR logowania, w tytule okna logów i jako autor wbudowanych motywów.
   - [x] Nazwa wyświetlana aplikacji „Aicord” (`CFBundleDisplayName`: ekran główny iOS). Menu i Dock na macOS biorą nazwę z `PRODUCT_NAME`, więc zmienią się dopiero razem z targetem (Etap 5.4). Klucze `UserDefaults` i wewnętrzne linki `paicord://` zostają.
   - [x] Opisy uprawnień (aparat, mikrofon, ruch, rozpoznawanie mowy) zamiast żartobliwych tekstów.
   - [x] Usunięcie `.github/FUNDING.yml` (przycisk Sponsor prowadził do llsc12) oraz workflowów `build.yml` i `release_pr.yml` (podpisywanie, Sparkle i webhooki Discorda na sekretach llsc12). `build_pr.yml` zostaje jako budowanie PR-ów bez podpisu.
   - [x] Usunięcie z `Localizable.xcstrings` tekstów po usuniętych ekranach.
   - [x] Usługa w pęku kluczy `net.smigi.aicord.Accounts` (zamiast `com.llsc12.Paicord.Accounts`) i katalog cache obrazków `net.smigi.aicord.imagecache`. Wymaga ponownego zalogowania; stary wpis `com.llsc12.Paicord.Accounts` można usunąć w Pęku kluczy.
6. **Lista kanałów:**
   - [x] Kategorie domyślnie rozwinięte; zapamiętywane są tylko te zwinięte przez użytkownika (nowy klucz `GuildCategory.<id>.Collapsed`, więc stare stany „zwinięte” się nie przenoszą).
   - [x] Nagłówek kategorii w stylu nagłówków list Apple: wersaliki, `footnote` semibold, szewron po prawej obracany przy zwijaniu, cienka linia między kategoriami (bez linii nad pierwszą widoczną pozycją). Czcionka w całej aplikacji to systemowy SF Pro.
   - [x] Kanały forum, multimediów i sceny z własną ikoną zamiast surowej nazwy typu („guildForum”) pod nazwą kanału.
7. **Weryfikacja:**
   - [x] Build macOS (arm64) i iOS bez nowych ostrzeżeń, zrzuty ekranu z obu platform.
   - [x] Poprawki po przeglądzie macOS: okno Ustawień startuje w rozmiarze 860×620, a pasek boczny ma co najmniej 210 pt (nazwy sekcji nie są ucinane; `navigationSplitViewColumnWidth` musi stać za `.searchable`); popover profilu ma 340×560 pt, przełącznik „Share My Activity” jako switch, „Log Out” na czerwono.
   - [x] Language (noc 30/31.10): „Discord Language” (`localization.locale` w ustawieniach proto, 32 języki Discorda, nazwy po swojemu i w języku czytelnika, zapis na koncie) i „App Language” z bieżącym językiem aplikacji oraz przyciskiem do ustawień systemu (iOS: strona aplikacji w Ustawieniach, macOS: Język i region → Aplikacje). Odczyt sprawdzony w symulatorze („Polski (Polish)”); zapisu na koncie nie testowałem.
   - [x] Polskie tłumaczenie `Localizable.xcstrings`: 780 wpisów (bez tych z `^[…](inflect: true)`, bo automatyczna odmiana nie obsługuje polskiego, i bez pustych), znaczniki formatu sprawdzone skryptem; `pl` w `knownRegions`. Nazwy sekcji Ustawień przez katalog zamiast surowych `String`.
8. **Poprawki interfejsu (po Ustawieniach):**
   - [x] iPhone startuje na Home zamiast na pustym ekranie czatu „:3 Select a channel to start chatting” (`chatOpen` domyślnie `false`); dopóki nie wybrano kanału, czatu nie da się wysunąć gestem.
   - [x] Kontener kanałów na Home: tło kończyło się nad paskiem zakładek (widać to było tylko w ciemnym motywie), teraz sięga pod pasek jak lista.
   - [x] Menu wiadomości od nowa (przytrzymanie na iOS, prawy przycisk na Macu). Na górze rząd szybkich reakcji (`ControlGroup` w stylu `.palette`, przy uprawnieniu `addReactions`): 5 emoji unicode z ulubionych, potem z najczęściej używanych w reakcjach i ogólnie (`frecencySettings`), uzupełnione domyślnymi 👍 ❤️ 😂 😮 😢, oraz „Add Reaction”, które otwiera picker. Wysyłanie reakcji jest wspólne z pickerem (`ReactionPickerTarget.react`). Dalej grupy: Reply, Edit Message, Mention; Copy Text, Copy Message Link (oraz Copy Message ID i Copy Author ID w Developer Mode); Mark Unread; Delete Message (na iOS z potwierdzeniem). „Mark Unread” działa: ack z ID o jeden mniejszym i `manual: true`, a czat nie oznacza kanału jako przeczytanego, dopóki go nie opuścisz (`ReadStateStore.manuallyUnread`). Usunięte: puste „Apps”, „Thread” (Aicord nie ma widoku wątków) i „Forward” (brak wyboru kanału docelowego i wyświetlania przekazanych wiadomości, czyli `message_snapshots`; osobne zadanie). Podgląd na iOS zostaje domyślny (uniesiona komórka).
   - [x] Forward: „Forward” w menu wiadomości otwiera wybór do pięciu celów (DM-y, grupy, kanały serwerów) z wyszukiwaniem i opcjonalnym komentarzem (wysyłanym jako osobna wiadomość). Wysyłka przez `message_reference` typu `forward`; przekazane wiadomości mają „Forwarded” i źródło (kanał, serwer, data), które otwiera oryginał. Sprawdzone z NAScin na NAScin w symulatorze; nie sprawdzone: forward do DM, kilka celów naraz, wysyłka z Maca.
   - [x] Menu serwera i kanału (przytrzymanie, prawy przycisk na Macu): „Mark as Read” (serwer jednym `POST /read-states/ack-bulk`, nowy endpoint `bulkAckReadStates`), „Pin to Top” (lokalnie w Aicord, `PinnedPlacesStore`: przypięte serwery nad folderami, kanały nad listą swojego serwera), „Mute” na 15 min, 1 h, 8 h, 24 h lub do odwołania (doszło `mute_config` w `ModifyUserGuildSettings`) i „Notify” (All Messages / Only @mentions / Nothing, przy kanale też „Use Server Default”; przy serwerze przełączniki @everyone/@here i wzmianek ról). Mute i Notify zapisywane na koncie przez `UserGuildSettingsStore`. Z menu serwera arkusz „Server Settings” (`ServerSettingsSheet`): powiadomienia i wyciszenie, wyjątki per serwer z Content & Social (`restrictedGuildIds`, `messageRequestRestrictedGuildIds`) i Data & Privacy (`activityRestrictedGuildIds`, `activityJoiningRestrictedGuildIds`) zapisywane przez `patchUserSettings`, oraz link do istniejącego edytora profilu serwera. Menu, przypinanie i arkusz sprawdzone w symulatorze; ustawień konta na prawdziwych serwerach nie zmieniano.
   - [x] Natywne listy: Home (kanały) i lista członków na systemowym `List`, bez własnego kontenera, tła i masek, więc niespójne rogi w ciemnym motywie zniknęły. Na Macu i iPadzie styl `.sidebar`, na iPhonie gęstsza zwykła lista jak w Apple Music. Kategorie jako sekcje zwijane systemowo z zapamiętaniem stanu (`GuildCategory.<id>.Collapsed`), systemowe zaznaczenie, lista członków z sekcjami ról. Zachowane: nieprzeczytane i wzmianki, ukryte kanały, przypięte, kanały głosowe z uczestnikami, wątki i forum, menu kontekstowe. Szczegóły i zrzuty: [LISTS_NOTES](https://github.com/lakafior/Aicord/blob/efa23601c9df2f55bed5f99ca5902f61bf246732/docs/LISTS_NOTES.md).
   - [x] Karty embedów `video` (YouTube i inne): miniatura z przyciskiem odtwarzania, tytuł, kanał, dostawca; otwiera film w aplikacji lub przeglądarce. Karty także dla wyników ankiet i alertów AutoMod, więc „Unsupported embed type” zniknęło.
   - [x] Add Friend po nazwie użytkownika w Messages → Friends (z czytelnymi błędami, np. 80004) i z profilu osoby. Prawdziwa wysyłka do sprawdzenia przez użytkownika.
   - [x] Invite People w menu serwera i w Server Settings: kanał, czas ważności (30 min do „nigdy”), limit użyć, kopiowanie i `ShareLink`. Sprawdzone na NAScin.
   - [x] Join: karta zaproszenia w czacie i podgląd po otwarciu linku (`resolveInvite`: ikona, nazwa, liczba członków), Join albo Open, gdy już jesteś na serwerze; parsowanie linków zaproszeń w AicordKit.
   - [x] Rozszerzenie Safari „Aicord Invites” (iOS i macOS): linki `discord.gg/…` i `discord.com/invite/…` otwierane w Aicord przez `aicord://invite/…`. Przekazanie linku sprawdzone na obu systemach; włączenie w Safari do zrobienia przez użytkownika. Przy AltStore z darmowym kontem zajmuje jedno z 3 App ID. Szczegóły: [INVITES_NOTES](https://github.com/lakafior/Aicord/blob/efa23601c9df2f55bed5f99ca5902f61bf246732/docs/INVITES_NOTES.md).
   - [x] Leave Server w menu serwera i w Server Settings (`DELETE /users/@me/guilds/{id}`), za alertem z Cancel; ukryte dla właściciela. Po wyjściu z otwartego serwera wraca na Home. Sprawdzone w symulatorze tylko do alertu i Cancel (Sciwand), na NAScin opcji nie ma.
   - [x] Server Settings → Invites: lista zaproszeń serwera (kanał, kto utworzył, użycia, ważność), Revoke za potwierdzeniem, kopiowanie linku, przesunięcie na iOS. Pokazywane przy Manage Server. Na NAScin unieważnione stare `EdxGVcWd` (noc 30/31.10).
   - [x] Ekran z instrukcją włączenia rozszerzenia Safari (Settings → Advanced → Safari Extension), na macOS ze stanem rozszerzenia i przyciskiem do ustawień Safari; przy pierwszym podglądzie zaproszenia otwartym w aplikacji jednorazowa podpowiedź (znika po „Not Now”, obejrzeniu instrukcji albo pierwszym linku z rozszerzenia).
   - [x] fix(macOS): kliknięcie linku w treści wiadomości nic nie robiło. Cała lista czatu miała `.onTapGesture` (focus pod Esc), który zjadał kliknięcia, zanim dotarły do `NSTextInteractionView` z Textual. Focus ustawia się teraz przy przewijaniu. Do sprawdzenia na Macu.
   - [x] fix: liczniki z `^[…](inflect: true)` w zwykłym `String` (użycia zaproszeń, załączniki w Forward) pokazywały surowy zapis; teraz przez `AttributedString(localized:)`.

---

### 🧪 Etap 9: Voice — kanały głosowe i rozmowy w DM
Startujemy po odświeżeniu UI. To port, nie merge. Bazą kodu jest gałąź [`upstream/voice`](https://github.com/llsc12/Paicord/tree/voice): działający szkic w Swifcie (dźwięk w obie strony, DAVE przez DaveKit, rozmowy w DM z dzwonieniem), ale odstaje o 126 commitów od upstream `main` i stoi na usuniętym w Etapie 5 stosie NIO. Wzorcem zachowania jest [Serein](https://github.com/ViceVerse-cz/Serein) (Rust, MIT/Apache, więc wolno adaptować do GPL-3): `crates/discord-voice/README.md`, `docs/voice.md`, `transport.rs` i `crypto.rs`. Jego DAVE (`davey`/OpenMLS) i audio (CPAL, Sonora, RNNoise) nie nadają się dla Swifta, więc bierzemy z niego zachowanie, nie kod.
1. **Modele (`DiscordModels`):**
   - [x] Przeniesienie z gałęzi voice `VoiceGateway.swift`, `VoiceGateway+Payloads.swift` i `RTP/` (RTP, RTCP, RTPType) oraz zmian voice-state w `Gateway.swift`, `Guild.swift` i `Voice.swift`. `ByteBuffer` → `Data`.
2. **Transport (`DiscordVoice`, bez NIO, AsyncHTTPClient, WSClient i Atomics):**
   - [x] WebSocket voice v8 na `URLSessionWebSocketTask`, jak w `UserGatewayManager`; UDP na Network.framework (`NWConnection`).
   - [x] Maszyna stanów jak w Serein: Resume z `seq_ack`, jeden niepotwierdzony heartbeat dozwolony, po drugim resume; najwyżej dwa resume z rzędu, potem ponowne dołączenie.
   - [x] Limity czasu: połączenie 15 s, UDP discovery 8 s, negocjacja DAVE 90 s (30 s dla kolejnego przejścia); UDP keepalive.
   - [x] Adresy UDP tylko publiczne i tylko te podane przez serwer; host WebSocket tylko z domen mediów Discorda.
3. **Szyfrowanie transportu (CryptoKit, bez swift-crypto):**
   - [x] `aead_aes256_gcm_rtpsize` (preferowany) przez `AES.GCM`.
   - [x] `aead_xchacha20_poly1305_rtpsize` (wymagany przez Discorda) jako własne HChaCha20 plus `ChaChaPoly` z CryptoKit.
   - [x] Testy z wektorami testowymi dla obu trybów rtpsize.
4. **DAVE (E2EE):**
   - [x] `llsc12/DaveKit` (oficjalny libdave przez C++ interop), przypięty do konkretnego commitu. `.interoperabilityMode(.Cxx)` tylko w targecie `DiscordVoice`; sprawdzić, czy nie psuje Swift 6 language mode w innych targetach. Psuł: importujący muszą dostać `-disable-cxx-interop-requirement-at-import`, szczegóły w [VOICE_NOTES](https://github.com/lakafior/Aicord/blob/efa23601c9df2f55bed5f99ca5902f61bf246732/docs/VOICE_NOTES.md).
   - [x] Zabezpieczenia z Serein: odrzucanie nieoczekiwanego ID grupy, użytkowników spoza listy uczestników, duplikatów i propozycji innych niż Add/Remove.
   - [x] Odzyskiwanie przy nieprawidłowej grupie; żadnych mediów przed zakończeniem przejścia; logi bez sekretów.
5. **Audio i aplikacja:**
   - [x] `VoiceConnectionStore.swift` z gałęzi voice: AVAudioEngine z voice processing (redukcja echa i szumu z systemu zamiast Sonora/RNNoise), Opus przez `swift-opus`.
   - [x] Jitter buffer i PLC jak w Serein: 8 pakietów na mówcę, start po 40 ms, najwyżej 3 pakiety PLC.
   - [x] `VoiceChannelsStore.swift`, `PCMFloatRingBuffer.swift`, uczestnicy kanałów głosowych w liście kanałów. Inaczej niż na gałęzi: uczestnicy z `GuildStore.voiceStates` (`VoiceChannelButton`), bufor i mikser w `DiscordVoice`.
   - [x] UI: `VoiceView`, `CallView` i pasek rozmowy w `ProfileBar`, dopasowane do Liquid Glass i obecnej nawigacji. Zamiast osobnych widoków: `VoiceCallBar` nad `ProfileBar`, akcesorium paska kart na iPhonie i przycisk połączenia w nagłówku DM.
   - [x] Wyciszenie, wyłączenie dźwięku, wybór urządzeń wejścia i wyjścia, push-to-talk. Ich ustawienia trafiają do pustej dziś strony Settings → Voice & Video.
   - [x] Nie przenosimy usunięć z gałęzi voice (`DiscordCache`, `GatewayEventHandler`, `BotAuthManager`), zmian nawigacji w `PaicordAppState` ani starych zależności.
6. **Weryfikacja:**
   - [x] PaicordLib i aplikacja (macOS, arm64) się budują, testy przechodzą.

---

### ✅ Etap 7: Własne biblioteki zamiast forków (`AicordKit`, `Textual`)
Szczegóły, decyzje i pomiary: [SLIM_NOTES](https://github.com/lakafior/Aicord/blob/efa23601c9df2f55bed5f99ca5902f61bf246732/docs/SLIM_NOTES.md). Binarka iOS (Release, arm64) 51,9 → 41,9 MB, skompilowany kod (`__text`) −42%; `.app` na macOS 60,9 → 51,5 MB.
1. **Odchudzenie `DiscordModels`:**
   - [x] Usunięcie modeli i endpointów tylko dla botów: interakcje, komendy aplikacji, logi audytu, automoderacja, webhooki (modele potrzebne do wyświetlania zostały).
   - [x] Usunięcie shardowania (`ShardCoordinator`), intencji i uwierzytelniania bota (`DiscordAuth`, `BotAuthManager`).
   - [x] Kod kopiowania: winne okazały się zagnieżdżone opcjonalne struktury wiadomości, użytkowników, profili, zaproszeń i emoji, nie `Guild`/`Gateway.Ready`. Przechowywane poza linią (`@Indirect`), więc kopia to jedno zwiększenie licznika referencji.
2. **Uproszczenie modułów:**
   - [x] Scalenie prawie pustych modułów i nazwa `AicordKit`, bez pozostałości DiscordBM.
3. **`Textual`:**
   - [x] Usunięty styl GitHub, przestarzałe API i renderowanie tabel, których aplikacja nie używa.
4. **Dalej (noc 30/31.10, [OVERNIGHT](https://github.com/lakafior/Aicord/blob/efa23601c9df2f55bed5f99ca5902f61bf246732/docs/OVERNIGHT.md)):**
   - [x] Typy tylko odbierane od Discorda (wiadomości, kanały, serwery, członkowie, komponenty, zdarzenia gatewaya…) są `Decodable` zamiast `Codable`, więc znikają ich `encode(to:)` i metadane. `Codable` zostaje dla tego, co się wysyła (payloady, gateway, aktywność) i co aplikacja zapisuje (`DiscordUser` w pęku kluczy); `Emoji` ma własne, małe kodowanie (`id`, `name`, `animated`). Z payloadów wiadomości zniknęło pole `components`, a z `CreateGuild` pola `roles` i `channels` (konto użytkownika ich nie wysyła). Binarka iOS (Release, arm64) 44,87 → 44,20 MB, `__text` 12,45 → 12,20 MB, `DiscordModels` 4,46 → 4,15 MB.
   - [x] `Textual/Tests`: target `TextualTests` z testami logiki (parser i rozszerzenia Discorda, tokenizery, formatery, model zaznaczania z nagranymi układami), 187 testów. Testy snapshotowe z PNG usunięte: wymagały swift-snapshot-testing, a wzorce nagrano dla stylów, których już nie ma. Test na 2500 fragmentów wykrył przepełnienie stosu w `TextBuilder` (sklejanie `Text` w łańcuch głębokości N); teraz sklejanie zrównoważone. Oczekiwania tokenizera i adresu emoji dopasowane do obecnego kodu (natywny tokenizer zamiast Prism.js, `.webp?size=44`).

---

### ✅ Etap 11: Aicord dla macOS — praca w tle (27.11)
   - [x] Tryb w tle: przy włączonym serwerze MCP albo powiadomieniach przez Maca czerwony przycisk ostatniego okna zostawia Aicorda w pasku menu (`MacBackground`, polityka `.accessory`, okna i ich widoki zwolnione, gateway, MCP i przekaźnik działają dalej), powrót z menu, Docka, Spotlight, linku albo powiadomienia otwiera jedno okno. ⌘Q zamyka jak dotąd; przełącznik w Ustawienia → Zaawansowane.

### ⏳ Etap 11: Aicord dla macOS (noc 30/31.10)
Szczegóły i lista do sprawdzenia na Macu: [OVERNIGHT](https://github.com/lakafior/Aicord/blob/efa23601c9df2f55bed5f99ca5902f61bf246732/docs/OVERNIGHT.md), punkt 5.
1. **Interfejs Maca:**
   - [x] `MacBaseplate`: `NavigationSplitView` z systemowym przełącznikiem paska bocznego (serwery i natywna lista kanałów), czat jako szczegóły, członkowie w inspektorze, tytuł okna = kanał, podtytuł = serwer, w pasku narzędzi Search (arkusz z wyszukiwarką) i lista członków. Stary układ zostaje pod Settings → Advanced → Classic Window Layout.
   - [x] Menu: `SidebarCommands`, View → Show Member List (⌥⌘M), Edit → Search… (⌘F), nowe menu Go: Direct Messages (⌘0), Open Channel in New Window (⇧⌘O), Mark Channel as Read (⇧⎋).
   - [x] Kanał w osobnym oknie (`WindowGroup(for: ChannelWindowValue.self)`) z menu kanału i z menu Go; okno ma własny `AicordAppState`, który nie zapisuje wyboru, więc główne okno otwiera się dalej na swoim kanale.
   - [x] Ustawienia jako systemowa scena `Settings` (⌘, i Aicord → Settings…) zamiast zwykłego okna.
   - [x] Poprawka (2.11): Settings → Notifications → Only Selected nie wysypuje aplikacji przy otwieraniu listy serwerów i kanałów ani listy osób. Drugie `.searchable` w otwartej stronie dokładało do paska narzędzi okna Settings element, który już tam był (wyszukiwarka paska bocznego), i `NSToolbar` rzucał wyjątek; na Macu pole wyszukiwania stoi teraz nad listą.
   - [x] Poprawka (2.11): listy serwerów i kanałów w Settings → Notifications (Only Selected i Silenced in Discord) pokazują tylko kanały, które widzisz. Uprawnienia liczone raz przy otwarciu listy, dla serwera nieotwartego na tymczasowym `GuildStore` bez subskrypcji i bez nasłuchu bramki.
   - [x] Poprawka (2.11): otwarcie forum nie wysypuje aplikacji na Macu. Forum miało własne `.searchable` obok pola wyszukiwania w pasku okna i własny tytuł w pasku; przy przełączaniu kanałów `NSToolbar` rzucał wyjątek przy wstawianiu elementu (po kilku przełączeniach między forum, ogłoszeniami i kanałami tekstowymi). Na Macu wyszukiwanie postów stoi nad listą, a tytuł forum daje okno.
   - [x] Poprawka (2.11): strony zarządzania serwerem (Channels, Roles, Emoji and Stickers, AutoMod, uprawnienia kanału) pokazują na Macu przycisk dodawania. W arkuszu ustawień serwera element paska `.primaryAction` otwartej strony się nie pojawiał, więc nie dało się utworzyć kanału; wspólny modyfikator `adminAction` stawia przycisk w pasku pod listą (na iOS zostaje w pasku narzędzi).
2. **Serwer MCP:**
   - [x] `AicordMCP/` (pakiet SwiftPM, tylko Foundation i Network): program `aicord-mcp` mówiący MCP (JSON-RPC 2.0) przez stdio, narzędzia `list_servers`, `list_channels`, `list_direct_messages`, `read_messages`, `search_messages`, wszystkie z `readOnlyHint`.
   - [x] Most w aplikacji (`MCPBridge`, tylko macOS): nasłuch tylko na `127.0.0.1:47823`, jedno zapytanie na połączenie, klucz porównywany w stałym czasie, najwyżej 30 wywołań na minutę, te same filtry co dla modelu, DM-y osobnym przełącznikiem. Domyślnie wyłączony (Settings → Advanced → Allow MCP Server, Copy Configuration for Claude, Reset Key).
   - [x] Sprawdzone na żywo 2.11 z Claude na Macu: konfiguracja z Settings → Advanced działa, `list_servers`, `list_channels`, `read_messages` i `search_messages` odpowiadają z otwartej aplikacji.
   - [x] Więcej narzędzi (2.11): wyszukiwanie z filtrami (osoba po nazwie albo ID, wzmianka, `has`, `author_type`, przypięte, zakres dat, kolejność, strony po 25, regex na wynikach do pięciu stron), `read_messages` z `before`/`after`/`around`, linkiem do wiadomości i regexem do 1000 wiadomości, wątki i posty forów (`list_threads`, czytanie wątku po sprawdzeniu kanału nadrzędnego), `find_members`, `list_mentions`, `list_unread`, `list_pinned`, `list_events`, `list_voice`. Kanały z kategoriami, typem, tematem i nieprzeczytanymi; przy każdej wiadomości `author_id`, w wynikach z serwera też `channel_id`; daty w strefie Maca. Błędy HTTP opisane słowami. Uprawnienia liczone ze sklepu serwera, także dla serwera nieotwartego w aplikacji.

---

### ⏳ Etap 12: Wydania (przygotowanie, noc 30/31.10)
Szczegóły, sekrety i kroki: [OVERNIGHT](https://github.com/lakafior/Aicord/blob/efa23601c9df2f55bed5f99ca5902f61bf246732/docs/OVERNIGHT.md), punkt 4. Nic nie zostało uruchomione na GitHubie.
1. **iOS:**
   - [x] `.github/workflows/release.yml`: tag `v*` → build Release `generic/platform=iOS` bez podpisu (`MARKETING_VERSION` z tagu, `CURRENT_PROJECT_VERSION` = numer przebiegu), `Payload/Aicord.app` w `Aicord-<wersja>.ipa`, wydanie na GitHubie z notatkami z najnowszej sekcji `SHIPPED.md` i linkiem do źródła.
   - [x] Źródło AltStore/SideStore (`scripts/altstore_source.py`, tylko biblioteka standardowa): wszystkie wydania z `.ipa` jako wersje, uprawnienia prywatności z `Info.plist`, publikacja `altstore.json` na GitHub Pages. Sprawdzone lokalnie na przykładowych danych (paginacja, szkice pomijane) i pakowanie `.ipa` na lokalnym buildzie Release (17 MB, z rozszerzeniem Safari).
2. **macOS:**
   - [x] Szkic `.github/workflows/release_macos.yml`: tymczasowy pęk kluczy z certyfikatem Developer ID, archiwum z hardened runtime, eksport `developer-id`, `notarytool` z kluczem API, `stapler`, `.zip` do tego samego wydania. Bez sekretów zadanie się pomija.
   - [x] Wybór mechanizmu aktualizacji: sprawdzanie API GitHuba zamiast Sparkle 2 (bez nowej paczki, działa też dla iOS z AltStore).

---

### 🧪 Etap 13: Brakujące funkcje Discorda — Paczki 1 i 2
Szczegóły, decyzje i testy: [PACK1_NOTES](https://github.com/lakafior/Aicord/blob/efa23601c9df2f55bed5f99ca5902f61bf246732/docs/PACK1_NOTES.md) i [PACK2_NOTES](https://github.com/lakafior/Aicord/blob/efa23601c9df2f55bed5f99ca5902f61bf246732/docs/PACK2_NOTES.md). Zapisy testowane tylko na NAScin.
1. **Paczka 1:**
   - [x] Wiadomości systemowe: `MessageCell.SystemMessage` z linią i ikoną dla przypięcia (skok do wiadomości), utworzenia wątku (otwiera wątek), startera wątku (wiadomość z kanału nadrzędnego), boostów i poziomów, zmiany nazwy i ikony, obserwowania kanału, połączeń w DM (czas, nieodebrane), dodania i usunięcia z grupy, AutoMod, Stage, zamkniętej ankiety, alertów bezpieczeństwa serwera i nowej emoji; komenda z menu kontekstowego jak slash-komenda; każdy inny typ to szara neutralna linia.
   - [x] Ankiety: `PollView` w treści wiadomości (pytanie, emoji, paski z liczbą i procentem, czas do końca, wiele odpowiedzi, Show Results, Vote, Remove Vote), głos przez `PUT /channels/{c}/polls/{m}/answers/@me` (`UserAPIEndpoint.createPollVote`), aktualizacja z `MESSAGE_POLL_VOTE_ADD`/`REMOVE`; tworzenie ankiety z menu „+” paska wiadomości.
   - [x] Przypięte: arkusz z listą (`GET /channels/{c}/pins`) i skokiem do wiadomości; Pin/Unpin w menu wiadomości.
   - [x] Przeglądarka wątków kanału tekstowego i ogłoszeniowego (aktywne i zarchiwizowane przez `threads/search`), wątek w zwykłym czacie z przyciskiem powrotu do kanału.
2. **Paczka 2:**
   - [x] Onboarding: `GET /guilds/{id}/onboarding` i `PUT …/onboarding-responses` (wybrane opcje i czasy wyświetlenia), arkusz Channels & Roles z pytaniami, emoji i wymaganymi odpowiedziami; reguły serwera (member verification): `GET …/member-verification`, `PUT …/requests/@me` z polem TERMS (zgoda), pytaniami tekstowymi i wyboru; oba otwierają się same w pierwszej dobie po dołączeniu, wiersze nad kanałami i pozycje w menu serwera.
   - [x] Slash-komendy: indeks komend serwera, DM i konta (`…/application-command-index`), podkomendy i grupy spłaszczone, opcje z typami, autouzupełnianie (`POST /interactions` typ 4 i `APPLICATION_COMMAND_AUTOCOMPLETE_RESPONSE`), wysłanie typu 2 z `session_id` i wynik z `INTERACTION_SUCCESS`/`FAILURE`.
   - [x] Głosówki: AVAudioEngine → 48 kHz mono → libopus z AicordKit → Ogg (OpusHead, OpusTags, strony co sekundę, CRC), fala 256 słupków w base64 i `duration_secs`, upload do chmury Discorda i wiadomość z flagą `IS_VOICE_MESSAGE`.
   - [x] Wydarzenia: lista z `with_user_count`, własne „Interested” z `GET /users/@me/scheduled-events`, `PUT`/`DELETE …/users/@me`, link do kanału lub miejsca, obrazek.
   - [x] Activities: karta „Open in Discord” z nazwą i ikoną aplikacji (`GET /applications/{id}/rpc`) nad polem wiadomości, gdy w kanale działa Activity (`EMBEDDED_ACTIVITY_UPDATE_V2`, liczba uczestników), i pod wiadomością z zaproszeniem do gry (`activity` + `application`). Eksperyment z uruchamianiem aktywności przeniesiony do „Później” w roadmapie.
3. **Interakcje z botami (1.11):** szczegóły i wynik testów w [BOT_INTERACTIONS_NOTES](https://github.com/lakafior/Aicord/blob/efa23601c9df2f55bed5f99ca5902f61bf246732/docs/BOT_INTERACTIONS_NOTES.md), bot testowy w `tools/testbot/`.
   - [x] Przyciski i selecty (v1 i v2) wysyłają `POST /interactions` typ 3, modal typ 5 z natywnym arkuszem (`INTERACTION_MODAL_CREATE`), stany wysyłania i porażki, ephemeral z Dismiss, „thinking…”, opcja typu załącznik, komendy z menu kontekstowego w „Apps”.
   - [x] Forum: nowy post (tytuł, treść, tagi) i wyszukiwanie po nazwie (niesprawdzone na żywo, NAScin nie ma forum).


### ✅ Etap 10: Intelligence — Live Text i wyszukiwanie po obrazkach (11.12)
   - [x] `ImageKnowledgeStore`: jeden magazyn wiedzy o obrazku na urządzeniu, kluczowany ID załącznika, w `ChannelIndexes/ImageKnowledge.json` obok indeksów kanałów: tekst z Vision (pusty, gdy go nie ma) i opis z modelu API z nazwą modelu. Opis ma pierwszeństwo, tekst go uzupełnia. Wcześniej opisy żyły tylko w pamięci (`MessageIntelligenceCache`, `ImageDescriptions`) i przepadały po zamknięciu aplikacji. Opis zapisywany od razu, tekst z opóźnieniem 1 s (indeksowanie zmienia wiele obrazków naraz); Delete Index go nie rusza.
   - [x] Describe Images i VoiceOver z modelem API najpierw biorą zapisany opis (bez wysyłania obrazka), a nowy zapisują; Regenerate pyta model od nowa. Zapasowy tekst z Vision przy błędzie modelu nie jest zapisywany jako opis.
   - [x] Live Text w przeglądarce załączników (`LiveTextController` w `ZoomableImageView`): `ImageAnalyzer` (tekst, kody, Visual Look Up) tylko dla otwartego, nieanimowanego obrazka, `ImageAnalysisInteraction` na iOS, `ImageAnalysisOverlayView` jako podwidok obrazka na macOS. Gesty przeglądarki (dwuklik, przesuwanie, stuknięcie) ustępują, gdy pod palcem jest tekst albo element Live Text. Odczytany tekst trafia do magazynu, więc indeksowanie nie czyta obrazka drugi raz. Zapisany opis z modelu widać nad obrazkiem (`SavedImageDescription`).
   - [x] Index Channel z obrazkami: po wiadomościach obrazki, które przeszły filtry (`readableImages`: bez spoilerów i ukrytych mediów), od najnowszych, najwyżej 400 na budowanie, każdy jako osobny wpis (`attachmentId`, klucz `id-attachmentId`) z tekstem „X shared an image: opis — tekst” i własnym wektorem, żeby długi tekst obrazka nie rozmywał wiadomości. Wynik z obrazka oznaczony „In an Image”. Ask About This Channel nie pobiera tej samej wiadomości dwa razy. Przełącznik Read Text in Images w arkuszu indeksu i w Settings → Intelligence → Images.
   - [x] Bateria: żadnego OCR tego, co przewija się na ekranie, ani zamawiania opisów bez prośby.
   - [x] Wyszukiwanie w indeksie rozpoznaje pytanie o obrazek („screenshot”, „zrzut”, „obrazek”, „zdjęcie”, „image”…): te słowa nie biorą udziału w dopasowaniu, a wpisy z obrazków dostają premię. Bez tego „screenshot z błędem 404” przegrywał z krótkimi wiadomościami o podobnym wektorze.
   - [x] Poprawka: `imageData` prosił proxy Discorda o 1024×1024, a proxy przycina do podanego rozmiaru, więc opis i tekst szerokiego zrzutu ekranu widziały tylko środek („ot Found”). Teraz proporcje obrazka zostają.
   - [x] Sprawdzone na żywo na Macu (NAScin, #ogólny, testowy zrzut z „404 Not Found”): zaznaczenie i kopiowanie tekstu Live Text, indeks 976 wiadomości i 2 obrazków, „screenshot z błędem 404” daje obrazek na pierwszym miejscu z „In an Image”, opis z Mistrala przetrwał ponowne uruchomienie i widać go w przeglądarce, Describe Images po restarcie bierze go bez wysyłania obrazka.

### ✅ Etap 10: Intelligence (faza 1 i 2)
Szczegóły, decyzje, testy i ryzyka: [INTELLIGENCE_NOTES](https://github.com/lakafior/Aicord/blob/efa23601c9df2f55bed5f99ca5902f61bf246732/docs/INTELLIGENCE_NOTES.md). Wszystko tylko do odczytu; przez zewnętrzne API testowane wyłącznie na treści z NAScin.
1. **Ustawienia:**
   - [x] Settings → Intelligence: Apple Intelligence na urządzeniu (z mapowaniem powodów niedostępności) albo API zgodne z OpenAI (klucz w pęku kluczy, lista modeli z `/models`, Test Connection), prywatność z notką „dokąd idą wiadomości”, DM domyślnie wyłączone.
2. **Tłumaczenie:**
   - [x] Framework Translation: „Translate” w menu wiadomości, tłumaczenie pod treścią z „Show Original”, język docelowy i automatyczne tłumaczenie wybranych języków.
3. **Podsumowania:**
   - [x] Summarize w czacie: nieprzeczytane / 100 / 500 / 1000, na urządzeniu etapami z postępem i anulowaniem, punkty z linkami do wiadomości.
   - [x] Catch Up z menu serwera i kanału.
4. **Czytanie i nadrabianie:**
   - [x] Explain Context: łańcuch odpowiedzi, wzmianki i okolica w rosnących oknach, ranking (`ContextRanker`), model ocenia po każdej rundzie, „Show Conversation”.
   - [x] Explain Slang and Terms, podsumowanie wątku i łańcucha odpowiedzi.
5. **Wyszukiwanie:**
   - [x] Wyszukiwarka jako narzędzie modelu (`search`, `messagesAround`, `replyChain`; `Tool` w Foundation Models i function calling przez API), z limitem wywołań i widocznym „czego szukał”.
   - [x] Ask About This Channel z linkami do źródeł.
   - [x] Search with a Sentence: zdanie → filtry Search (serwer, kanał, osoba, daty, „zawiera”).
6. **Porządek i bezpieczeństwo:**
   - [x] Ważne wiadomości z wyciszonych kanałów oceniane lokalnym modelem.
   - [x] Ostrzeżenie przed oszustwem w DM od nieznajomych (na urządzeniu).
   - [x] Describe Images: tekst z obrazka przez Vision na urządzeniu, opis przez model API.
   - [x] Filtr słów, zablokowani, spoilery i ukryte media wrażliwe nigdy nie trafiają do modelu.
7. **Dokończenia (noc 30/31.10, [OVERNIGHT](https://github.com/lakafior/Aicord/blob/efa23601c9df2f55bed5f99ca5902f61bf246732/docs/OVERNIGHT.md)):**
   - [x] `SemanticRanker` w AicordKit: wektory zdań z `NLContextualEmbedding` (model dla pisma łacińskiego, 512 wymiarów, m.in. PL i EN, na urządzeniu) i wspólne słowa (bez diakrytyków, z odciętymi końcówkami, prefiksy liczone częściowo). Bez modelu wektorów działa samo dopasowanie słów. 6 testów.
   - [x] Search with a Sentence: wyniki od najtrafniejszych względem całego zdania (przełącznik Most Relevant / Newest), w tym nazwy plików i tytuły embedów; gdy żadna wiadomość nie ma wszystkich słów kluczowych, ostatnie wiadomości z zakresu uszeregowane według zdania. Serwer nazwany w zdaniu jest rozpoznawany także wtedy, gdy model go pominie.
   - [x] Opisy obrazów dla VoiceOver: gdy VoiceOver działa, obraz bez tekstu alternatywnego dostaje etykietę z tekstem odczytanym przez Vision na urządzeniu (Settings → Intelligence → Accessibility, domyślnie włączone), a opcjonalnie opis od modelu API (domyślnie wyłączone; w DM tylko z „Use in Direct Messages”). Alt text od nadawcy ma pierwszeństwo; spoilery i ukryte media wrażliwe to „Hidden image”. Wynik zapamiętany na sesję.
   - [x] Lokalne serwery modeli: wyjątek ATS `NSAllowsLocalNetworking` i opis `NSLocalNetworkUsageDescription`; adres bez schematu dostaje `http://` dla `localhost`, nazw bez kropek, `.local` i prywatnych IPv4 (inne `https://`); podpowiedzi w ustawieniach. Sprawdzone w symulatorze na podstawionym serwerze na `localhost:8099` (Load Models), Ollamy na tym Macu nie ma.
   - [x] Okno 4 tys. tokenów: odpowiedzi z narzędziami na urządzeniu (Ask, Explain Context) mają limit czasu, czytelne błędy i przy przepełnieniu okna drugą próbę bez narzędzi na przyciętym prompcie. Sprawdzone: Ask na urządzeniu w NAScin #ogólny „Who posted the ipa file and what was it called?” → „Lakafi posted the ipa file and it was called Kite.ipa.” z linkiem do wiadomości.
   - [x] „Index Channel” (menu ✨ w kanale): ostatnie 500–5000 wiadomości pobierane po 100 z przerwą 350 ms, z paskiem postępu i anulowaniem, przez te same filtry co dla modelu, z wektorem zdania; plik JSON w Application Support (`ChannelIndexes/<kanał>.json`, ok. 190 B na wiadomość bez wektora, ok. 2 KB z wektorem). Wyszukiwanie po sensie z przejściem do wiadomości, rozmiar na dysku, „Add New Messages”, „Delete Index” z potwierdzeniem. Ask dokłada do 4 (urządzenie) / 10 (API) starszych wiadomości z indeksu. Sprawdzone na NAScin #ogólny: 925 wiadomości, 173 kB, „kite ipa” → wiadomość z Kite.ipa, usunięcie.
   - [x] Rerankowanie bez indeksu: narzędzie `search` modelu z 25 wyników Discorda oddaje te najbliższe pytaniu (6 na urządzeniu, 15 przez API), a Ask na urządzeniu bierze 5 najnowszych i 15 najlepiej pasujących z ostatnich 50 wiadomości.

### ✅ Etap 14: Reszta do Discorda 1:1 — punkt 1, powiadomienia przez Maca (27.11)
1. **Powiadomienia:**
   - [x] Mac jako przekaźnik powiadomień dla zamkniętego Aicorda na iOS, przez CloudKit, bez własnego serwera i klucza `.p8`: Mac zapisuje rekord `RelayNotification` w prywatnej bazie iCloud (kontener `iCloud.net.smigi.aicord`), iOS ma `CKQuerySubscription` z widocznym alertem. Na iOS jedno źródło powiadomień o wiadomościach do wyboru („Tego urządzenia” albo „Twojego Maca”), więc bez dubli i bez znacznika aktywności. Serie łączone (pierwsza od razu, reszta jako „N new messages” po ok. 10 s, limit na godzinę), rekordy starsze niż godzina Mac usuwa co 15 minut, powiadomienia przeczytanych kanałów iOS zdejmuje. Buildy bez entitlementu (niepodpisane IPA, AltStore, SideStore) pokazują „Not available”. Sprawdzone na żywo na NAScin: push przy zamkniętej i otwartej aplikacji, otwieranie kanału, seria, Reply i Mark as Read, Mac w trybie w tle.
   - [x] Po drodze: asynchroniczne metody `UNUserNotificationCenterDelegate` wywracały zimny start po stuknięciu (SIGABRT w `_performBlockAfterCATransactionCommitSynchronizes:`), teraz completion handlery na głównym wątku; otwieranie z zewnątrz przy zimnym starcie czeka na główne okno (`pendingExternalOpen`); Reply i Mark as Read łączą gateway w tle i wymagają odblokowania.

### 🧪 Etap 14: Reszta do Discorda 1:1 — punkt 2, odbiór wideo (12.11)
Napisane i sprawdzone testami pakietu (RTP → ramki H.264 → dekoder systemowy), bez testu na żywej rozmowie: na NAScin nie ma drugiej osoby z kamerą.
2. **Wideo:**
   - [x] Modele: Video (op 12) dekoduje się także bez `type` i `rtx_ssrc` (tak wysyła serwer; wcześniej cały pakiet był odrzucany), `ssrc`/`rtx_ssrc` warstw, Media Sink Wants (op 15) bez pustego `pixelCounts`; na głównym gatewayu `STREAM_CREATE`, `STREAM_SERVER_UPDATE`, `STREAM_UPDATE`, `STREAM_DELETE`, Watch Stream (op 20) i `StreamKey`.
   - [x] `VoiceGatewayManager`: Identify z `video: true`, w Select Protocol H.264 tylko do odbioru (typ 103, RTX 104), po Session Description własny Video z zerami (bez niego serwer nie przysyła obrazu), mapa użytkownik → warstwa o najwyższej jakości, Media Sink Wants `any: 100` i 0 dla każdej warstwy wideo, której nikt nie ogląda.
   - [x] `H264Depacketizer` (RFC 6184: pojedyncze NAL, STAP-A, FU-A) składa ramkę Annex B z 4-bajtowymi kodami startu, czyli bajt w bajt to, co zaszyfrował libdave nadawcy; okno 48 pakietów na zamianę kolejności, po stracie czeka na klatkę kluczową i prosi o nią przez RTCP PLI (najwyżej raz na sekundę, szyfrowane jak RTP z 8 bajtami nagłówka jako AAD).
   - [x] DAVE dla wideo (`daveDecryptorDecrypt` z typem video) na złożonej ramce; `VideoSampleBuilder` robi z niej `CMSampleBuffer` (AVCC, opis formatu z SPS/PPS), który `AVSampleBufferDisplayLayer` dekoduje sam.
   - [x] Go Live: `VoiceConnectionStore.watch(_:)` wysyła Watch Stream, a po `STREAM_CREATE` i `STREAM_SERVER_UPDATE` otwiera drugie połączenie voice (`isStream`: `server_id`/`channel_id` z `rtc_server_id`/`rtc_channel_id`, sesja rozmowy, grupa DAVE o numerze `rtc_server_id − 1`, nic nie nadaje). Jeden stream naraz.
   - [x] `VideoPanel` nad czatem kanału głosowego, w którym jesteśmy: lista osób z kamerą lub streamem, wybrany obraz nad wiadomościami; obraz jest odbierany tylko dla tego, co widać.
   - [x] H.265 obok H.264 (RFC 7798: jednostki agregujące i fragmentujące; `VideoDepacketizer` zastąpił `H264Depacketizer`), ogłaszany z wyższym pierwszeństwem tam, gdzie urządzenie dekoduje go sprzętowo; test koduje i dekoduje oba kodeki systemowym koderem.
   - [x] Retransmisje: brakujące pakiety są zgłaszane przez RTCP Generic NACK (do 3 razy co 80 ms, okno 128 pakietów), a pakiet RTX (typ 102/104, źródło `rtx_ssrc` albo `ssrc + 1`) wraca na swoje miejsce; dopiero gdy to nie pomoże, czekamy na klatkę kluczową.
   - [x] Dźwięk streamu: `VoiceAudioEngine.addPlayback` dokłada do miksera osobny odtwarzacz na każdy oglądany stream; ogłuszenie obejmuje także streamy.
   - [x] Kilka obrazów naraz (siatka, kilka streamów równocześnie, każdy na własnym połączeniu) i pełny ekran: `fullScreenCover` na iOS, osobne okno otwierane w trybie pełnoekranowym na Macu.
   - [x] Rozmowy DM: `VoiceConnectionStore.callVoiceStates` trzyma stany voice z `CALL_CREATE`, `CALL_UPDATE` i `VOICE_STATE_UPDATE` bez serwera, więc panel wideo działa też w DM i grupach.
   - [x] Nadawanie: `VideoEncoder` (H.264 z VideoToolbox, czas rzeczywisty, bez klatek B, klatka kluczowa co 4 s i na żądanie), `VideoPacketizer` (pojedyncze NAL i FU-A do 1100 bajtów), DAVE dla całej ramki, rozszerzenie nagłówka RTP jak w klientach Discorda, Sender Report co 5 s. W Identify jedna warstwa (`rid` 100), SSRC wideo z Ready (albo `ssrc + 1`), własny Video (op 12) z rozmiarem i bitrate. PLI/FIR od serwera i Media Sink Wants z zerem dla naszego SSRC (nikt nie ogląda: nie wysyłamy) są obsłużone; test puszcza własne ramki przez pakiety i szyfr z powrotem do odbiornika.
   - [x] Własna kamera (`CameraCapture`, 720p/30, 1,5 Mb/s): przycisk w pasku rozmowy, `self_video` w stanie voice, podgląd własnego obrazu w panelu wideo.
   - [x] Udostępnianie ekranu na Macu (`ScreenCapture`: systemowy `SCContentSharingPicker`, do 1080p/30, 3,5 Mb/s): Create Stream (op 18), własne połączenie streamu jako nadawca (`isStreamOwner`), Delete Stream (op 19) przy końcu; obraz, który się nie zmienia, idzie ponownie co sekundę, żeby dołączający dostał klatkę. Bez dźwięku systemu.
   - [x] Dźwięk oglądanego streamu w stereo (dekoder Opus z dwoma kanałami na połączeniu streamu, osobny format odtwarzacza).
   - [x] Podgląd streamu przed wejściem: `GET /streams/{key}/preview`, miniatura odświeżana co minutę zamiast zwykłego przycisku.
   - [x] Udostępnianie ekranu z iOS (13.11): rozszerzenie Broadcast `AicordBroadcast` (ReplayKit, tryb sample buffer) obraca obraz do pionu lub poziomu (`VTPixelRotationSession`), koduje go tym samym `VideoEncoder` (plik kompilowany wprost do rozszerzenia, dłuższy bok do 1920) i wysyła zakodowane ramki do aplikacji przez gniazdo Unix w kontenerze App Group (`BroadcastLink`). Aplikacja, która żyje w tle dzięki trybowi audio, nasłuchuje tylko w trakcie rozmowy i puszcza ramki tą samą ścieżką Go Live co Mac; w drugą stronę idą prośba o klatkę kluczową i koniec. Rozszerzenie nie zna konta ani Discorda. To czwarty App ID: świadoma decyzja (większość instaluje przez LiveContainer, docelowo AltStore PAL), darmowe konto w AltStore ma limit trzech.
   - Nie zrobione: AV1. libdave szyfruje ramkę AV1 w układzie, który trzeba odtworzyć co do bajtu (OBU bez pola rozmiaru w ostatnim), do tego opis formatu wymaga parsowania nagłówka sekwencji, sprzętowy dekoder mają tylko nowsze układy, a system nie ma kodera AV1, którym dałoby się to przetestować. Ogłoszenie AV1 bez testu zepsułoby obraz od nadawców, którzy dziś schodzą do działającego H.265/H.264.

### 🧪 Etap 14: Reszta do Discorda 1:1 — punkt 3 (1.11)
3. **Zarządzanie serwerem (dla moderatorów):** szczegóły i testy w [PL_ONBOARDING_ADMIN_NOTES](https://github.com/lakafior/Aicord/blob/efa23601c9df2f55bed5f99ca5902f61bf246732/docs/PL_ONBOARDING_ADMIN_NOTES.md).
   - [x] Tworzenie serwera od zera (`POST /guilds`) i z szablonu (`GET /guilds/templates/{code}` z podglądem, `POST /guilds/templates/{code}`), przycisk „+” na końcu listy serwerów.
   - [x] Moderacja z profilu (także z listy członków) i z menu wiadomości: timeout (`communication_disabled_until`), zdjęcie timeoutu (jawne `null`), kick, ban z `delete_message_seconds`, unban; potwierdzenie i powód w `X-Audit-Log-Reason`. Widoczne z uprawnieniem i hierarchią ról jak w Discordzie. Na żywo sprawdzone tylko arkusze i role na sobie; kick, ban i timeout drugiej osoby niesprawdzone.
   - [x] Kanały i kategorie: tworzenie, nazwa, temat, slowmode, NSFW, kategoria, usuwanie z potwierdzeniem, kolejność przeciąganiem w kategorii (`PATCH /guilds/{id}/channels`).
   - [x] Role: lista, tworzenie, nazwa, kolor (próbki Discorda i własny), osobno na liście, wzmianki, podstawowe uprawnienia, usuwanie; nadawanie i odbieranie członkom.
   - [x] Dziennik audytu (`GET /guilds/{id}/audit-logs`, nowy model `GuildAuditLog`), lista banów.
   - [x] Uprawnienia kanału i kategorii (nadpisania dla ról i osób, trzy stany), kolejność kategorii (arkusz) i ról (przeciąganie, `PATCH /guilds/{id}/roles`), pełna lista uprawnień roli, ikony ról (emoji albo obraz, przy funkcji `ROLE_ICONS`), AutoMod (`/auto-moderation/rules`), emoji i naklejki, usuwanie serwera przez właściciela (`POST /guilds/{id}/delete`, z MFA). Noc 1/2.11, [OVERNIGHT2_NOTES](https://github.com/lakafior/Aicord/blob/efa23601c9df2f55bed5f99ca5902f61bf246732/docs/OVERNIGHT2_NOTES.md).

### 🧪 Etap 15: Lepsze niż Discord — Paczka C i formatowanie (noc 1/2.11)
Szczegóły i testy w [OVERNIGHT2_NOTES](https://github.com/lakafior/Aicord/blob/efa23601c9df2f55bed5f99ca5902f61bf246732/docs/OVERNIGHT2_NOTES.md).
1. **Paczka A, dokończenie:**
   - [x] Ghost ping przez edycję: wzmianka usunięta z treści wiadomości (z drugiego konta niesprawdzone).
3. **Paczka C:**
   - [x] Prywatne notatki i tagi przy osobach, tylko lokalnie (profil, lista członków, wspólne serwery).
   - [x] Eksport kanału do Markdown albo PDF, na żądanie (do 5000 wiadomości, strona co 0,9 s).
   - [x] Tryb offline: ostatnie 100 wiadomości z 40 ostatnio otwartych kanałów na dysku, czytnik i stan „Offline”.
4. **Formatowanie wiadomości:**
   - [x] Formatowanie zaznaczenia (menu edycji na iOS, menu pod prawym przyciskiem i skróty na Macu).
   - [x] „Formatted Message”: edytor z podglądem przez Textual, nagłówki, `-#`, listy, cytat, blok kodu z językiem, znacznik czasu, wzmianki, emoji.

### 🧪 Etap 12 i 14.1 (noc 1/2.11)
   - [x] Powiadomienie o aktualizacji przez `releases/latest` (raz dziennie, baner, wyłącznik, 404 = brak wydań).
   - [x] README: granica powiadomień push na iOS.

### 🧪 Etap 16: Kanały Stage (2.11)
Stage był odłożony do „Później albo wcale”; zrobiony na prośbę po zobaczeniu Stage na cudzym serwerze. Testy tylko na Aicord Test.
   - [x] Kanał Stage otwiera czat jak kanał głosowy, a nad czatem panel sceny (`StagePanel`): temat, mówcy z obwódką mówienia, widownia z podniesionymi rękami, przyciski.
   - [x] Słuchanie przez istniejący stos głosu (`VoiceConnectionStore`): na Stage dołącza się na widownię (`suppress`), mikrofon jest zamknięty, dopóki nie wejdzie się na scenę; w pasku rozmowy ręka zamiast mikrofonu.
   - [x] Ręka: `PATCH /guilds/{id}/voice-states/@me` z `request_to_speak_timestamp` (teraz) albo jawnym `null`; wejście na scenę i przyjęcie zaproszenia: `suppress: false`; powrót na widownię: `suppress: true`.
   - [x] Stage instances z READY i GUILD_CREATE oraz zdarzeń `STAGE_INSTANCE_*` w `GuildStore`, a gdy ich brak, `GET /stage-instances/{kanał}`.
   - [x] Moderator (Manage Channels, Mute Members i Move Members): rozpoczęcie z tematem, zmiana tematu, zakończenie, zaproszenie do mówienia i przeniesienie na widownię (menu kontekstowe osoby), typ „Stage” w New Channel.
   - [x] Na żywo (Mac, Aicord Test, kanał `scena-test`, własna kompilacja obok aplikacji z /Applications): rozpoczęcie, słuchanie, podniesienie i opuszczenie ręki, wejście na scenę, powrót na widownię, zakończenie. Na Aicord Test włączona Społeczność (wymóg Stage).

### 🧪 Etap 15: Paczka D — opcje znane ze Swiftcorda (10.11)
Zrobione autonomicznie na gałęzi; decyzje i lista do przeklikania w notatkach sesji. Testy tylko na NAScin; zewnętrzne serwisy uploadu nie testowane na żywo.
   - [x] Prywatność pisania: Always / Only in Direct Messages / Never (`Aicord.Composer.TypingIndicator`), bez wywołania `typing`, gdy wyłączone. Kopie do wysłania nie wysyłają już wskaźnika.
   - [x] Czyszczenie linków przy wklejaniu (iOS i macOS): `LinkCleaner` w `AicordKit`, 10 reguł z hostami, przełącznik każdej reguły.
   - [x] Prywatne nazwy plików (losowe 12 znaków, rozszerzenie i `SPOILER_` zostają) i usuwanie EXIF/GPS (`ImageMetadata`, bez rekompresji, orientacja zostaje). Załączniki przygotowywane przed `createAttachments` (`MessageDrainStore.prepareUploads`).
   - [x] Dzielenie długich wiadomości (`MessageSplitter`): akapit, linia, zdanie, słowo; blok kodu w całości albo cięty między liniami z zamknięciem i ponownym otwarciem; odpowiedź z pierwszą częścią, załączniki z ostatnią; podgląd liczby części w polu i w Formatted Message.
   - [x] Większe pliki przez wybrany serwis (`ExternalUpload`): catbox, litterbox, własny S3/R2 (SigV4 sprawdzony wektorem AWS), sekrety w pęku kluczy, pytanie przy każdym pliku, link dopisywany do pola.
   - [x] Emoji i naklejki bez Nitro (domyślnie wyłączone): linki CDN z pickera w polu wiadomości, reakcje bez zmian. Przy okazji zakładka Stickers (była „Coming Soon”): naklejki serwerów z wyszukiwaniem, wysyłane przez `sticker_ids`.
   - [x] Globalny Quick Switcher na Macu: Carbon `RegisterEventHotKey` (bez Dostępności), pięć skrótów do wyboru, Settings → Keybinds → Global; otwiera switcher w głównym oknie nad innymi aplikacjami.
   - [x] Synchronizacja z trybem skupienia: `AicordFocusFilter` (`SetFocusFilterIntent`) ze statusem i wyciszonymi serwerami; status zmienia otwarta aplikacja (albo przy następnym połączeniu) i wraca po wyłączeniu trybu, wyciszenie tylko lokalnie w powiadomieniach.

### 🧪 Etap 15: Paczka B i D, reszta (27.11)
   - [x] „Open Channel” w Skrótach: opcjonalny parametr serwera (`PlaceOptionsProvider`, z pozycją Direct Messages `@me`), a lista kanałów zależy od niego (`@IntentParameterDependency`): z wybranym serwerem wszystkie jego kanały, bez niego jak dotąd DM-y i 60 pierwszych. Działanie w aplikacji Skróty nie sprawdzone na żywo.
   - [x] Usuwanie lokalizacji z filmów (`VideoMetadata` w `AicordKit`): eksport passthrough z `AVMetadataItemFilter.forSharing()` i metadanymi bez pozycji lokalizacji, potem sprawdzenie pliku; gdy lokalizacja zostaje, film nie idzie. Dotyczy filmów z biblioteki, z plików i z aparatu; test z filmem zapisanym przez `AVAssetWriter`.
   - [x] Standardowe paczki naklejek Discorda w zakładce Stickers (`GET /sticker-packs`, raz na uruchomienie, `StickerPackStore`): po naklejkach serwerów, wysyłane zawsze (darmowe dla wszystkich); naklejki Lottie w pickerze rysowane nieruchomo tym samym rendererem co w wiadomościach.
   - [x] Captcha nad arkuszami: `.challengeSheets()` pokazuje captchę i MFA z najbardziej wewnętrznego widoku (zaproszenie, Add Friend), stały identyfikator captchy, zamknięcie captchy odpowiada na żądanie.
   - [x] Panel profilu w DM: akcje rozmowy w kolumnie przycisków pod Add Friend (`DMActionColumn`, `ProfileActionButtonStyle`).

### 🧪 Karty kanałów i poprawki (11.12)
   - [x] Karty kanałów jak w przeglądarce (iOS i macOS): `AicordAppState.tabs` i `activeTabID`, aktywna karta idzie za wyborem kanału (`syncActiveTab`), więc kanał wybrany gdziekolwiek otwiera się w bieżącej karcie; „Open in New Tab” w menu kanału i rozmowy. Przełączanie (`activate`) omija setter serwera, który otworzyłby ostatni kanał serwera zamiast kanału karty. Jedna karta = brak paska. Karty zapisane w `UserDefaults` (`AppState.ChannelTabs`), czyszczone przy wylogowaniu i przy opuszczeniu serwera lub zamknięciu rozmowy (z samych zdarzeń `GUILD_DELETE` bez `unavailable` i `CHANNEL_DELETE`, bo listy serwerów przy starcie wypełniają się stopniowo). Mac: pasek nad czatem, ⌘T, ⌃Tab/⌃⇧Tab, Close Tab w menu Go. iPad i układ LargeBaseplate na Macu: ten sam pasek (`ChannelTabStrip`). iPhone: przycisk z liczbą kart obok strzałki wstecz i arkusz z listą (New Tab, przesunięcie zamyka).
   - [x] Lista członków na Macu: `ScrollView` + `LazyVStack` zamiast `List`, który na serwerach z dziesiątkami tysięcy osób przechodził przez wszystkie wiersze w `NSOutlineView` i zawieszał aplikację.
   - [x] Wideo: `NativeVideoPlayer` (`AVPlayerView` / `AVPlayerViewController`) zamiast SwiftUI `VideoPlayer`, który crashował na Macu; w wiadomości tylko plakat z przyciskiem, odtwarzanie w przeglądarce załączników; na iOS kategoria `.playback`.
   - [x] Cytat nad odpowiedzią na iOS: cała linia jest przyciskiem, który wywołuje `ChannelStore.jump(to:)`.
