==============================================================================
Using the Simple DirectMedia Layer on Atari
==============================================================================


    If you want to build SDL from sources to create SDL programs on Atari:
        see sections I - II.

    If you want to create SDL programs on Atari using SDL binary build,
        download it from my web site (URL at end of this file).

    If you want to configure a program using SDL on Atari,
        see sections IV - VI.


==============================================================================
I.  Building the Simple DirectMedia Layer libraries:
    (This step isn't necessary if you have the SDL binary distribution)

  Do the classic configure, with --disable-shared --enable-static and:

    Tos version (should run everywhere):
      --disable-threads
    Tos does not support threads.

    MiNT version (maybe Magic, only for multitasking OS):
      --enable-pthreads --enable-pth
    Mint and Magic may supports threads, so audio can be used with current
    devices, like Sun audio, or disk-writing support. Like Tos, interrupt
    audio without threads is more suited for Atari machines.

  Then you can make ; make install it.

==============================================================================
II. Building the Simple DirectMedia Layer test programs:

  Do the classic configure, then make.

  Always use 'sdl-config --libs' or 'pkg-config --libs sdl' when linking SDL
  in to get the proper flags and libraries. '-Wl,--msuper-memory' is one of
  flags, it prevents crashing of SDL-linked programs in FreeMiNT with memory
  protection. Alternatively, use 'flags -S <executable>' to achieve the same.

  Run them !

==============================================================================
III.  Enjoy! :)

  If you have a project you'd like announce, or want to ask questions, go
  ahead and join the discussion forum for SDL, with categories for
  development, announcements, games and repository commits. Sign up at:
  https://discourse.libsdl.org

==============================================================================
IV.  What is supported:

Keyboard (XBIOS, GEM(1), Ikbd)
Mouse (XBIOS, GEM(2), Ikbd)
Video (XBIOS (Fullscreen), GEM (Windowed and Fullscreen))
Timer (Timer C interrupt, GNU pth library)
Joysticks (XBIOS, Ikbd) and joypads (Hardware)
Audio (XBIOS, Hardware)
Threads (Multitasking OS only via GNU pth library)
Shared object loader (using LDG library from http://ldg.atari.org/)
Audio CD (MetaDOS)
OpenGL (using Mesa offscreen rendering driver)

Joypad driver always uses hardware access.
OpenGL driver always uses OSMesa.

(1) GEM does not report AltrGr and CAPSLOCK key states, so Kbshift() (a BIOS
function) is used to report those key events.
(2) GEM does not report relative mouse motion, so xbios mouse driver is used
to report this type event.

==============================================================================
V.  Environment variables:

SDL_VIDEODRIVER:
	Set to 'shifter' to force shifter video driver. Uses XBIOS/Ikbd events
	driver.
	Set to 'xbios' to force xbios video driver. Uses XBIOS/Ikbd events
	driver.
	Set to 'gem' to force gem video driver. Uses an internal events driver.

SDL_VIDEO_ALIGNED_WINDOWS:
	Set to force aligning of the window's x coordinate to a 16-pixel
	boundary (e.g. for speed reasons)

SDL_AUDIODRIVER:
	Set to 'xbios' to force Atari Xbios audio driver
	Set to 'dma8' to force Atari DMA audio driver
	Set to 'audio' to force Sun /dev/audio audio driver
	Set to 'disk' to force disk-writing audio driver

SDL_ATARI_EVENTSDRIVER
	Set to 'ikbd' to force IKBD 6301 events driver (xbios video only)
	Set to 'xbios' to force XBIOS events driver (TOS >= 2.x or MagiC)
	Set to 'gem' to force GEM events driver (gem video only)

SDL_JOYSTICK_ATARI:
	Use any of these strings in the environment variable to enable or
	disable a joystick:

	'atari-joy1-[on|off]' for joystick on IKBD port 1 (read by whichever
	    events driver is active; 'ikbd-joy1' and 'xbios-joy1' still work)
	'porta-pad-[on|off]' for joypad and/or teamtap on port A
	'porta-joy0-[on|off]' for joystick 0 on port A
	'porta-joy1-[on|off]' for joystick 1 on port A
	'porta-lp-[on|off]' for lightpen on port A
	'porta-anpad-[on|off]' for analog paddle on port A
	'portb-pad-[on|off]' for joypad and/or teamtap on port B
	'portb-joy0-[on|off]' for joystick 0 on port B
	'portb-joy1-[on|off]' for joystick 1 on port B
	'portb-anpad-[on|off]' for analog paddle on port B

	Default configuration is:
		'atari-joy1-on'
		'porta-pad-on portb-pad-on' (if available on the machine)

	port[a|b]-[pad|joy?|lp|anpad]-* strings are mutually exclusives.
	On such a port, you can only use a joypad OR 1 or 2 joysticks OR
	a lightpen OR an analog paddle. You must disable joypad before
	setting another controller.

	The second joystick port on IKBD is used by the mouse, so not usable.
	Another problem with the IKBD: mouse buttons and joystick fire buttons
	are wired together at the hardware level, it means:
		port 0                port 0           port 1
		mouse left button  = joystick fire 0 = joystick fire 1
		mouse right button = joystick fire 1 = joystick fire 0

	Descriptions of joysticks/joypads:
	- Joypads: 1 hat, 17 buttons (Atari Jaguar console-like).
	- Joysticks: 1 hat, 1 button.
	- Lightpen, analog paddles: 2 axis, 2 buttons. The 2 buttons are those
	  affected to 1 button joysticks on the same port.

==============================================================================
VI.  More informations about drivers:

OpenGL:
	OpenGL is provided by a statically linked OSMesa (libOSMesa.a), the
	OpenGL context is taken care of by SDL itself, you just have to use
	gl* functions. Programs not calling any gl* function don't link OSMesa
	at all. SDL_GL_LoadLibrary() accepts only NULL, i.e. the linked OSMesa.

Shifter video:
	Xbios video with its own VBL handler, used by default on ST, STE, TT
	and Falcon. Not available with a NOVA card, Vampire V4, FireBee or
	CTPCI booted on the Radeon; xbios video is used instead.

	Same modes as xbios video.

	SDL_TRIPLEBUF is supported: page flipping with two back buffers.

	SDL_Flip() always waits for the next vertical blank sync if the
	previous SDL_Flip() returned during the same screen refresh (the
	time from one vertical blank to the next) as the current call. So
	programs calling SDL_Flip() more often than the screen refreshes
	behave the same way as with double buffering.

	Otherwise SDL_Flip() returns at once and the frame is shown at the
	next vertical blank. This is what triple buffering is for: with
	double buffering, a frame slightly longer than one refresh would
	wait for the next vertical blank, and the program would drop to
	half the refresh rate.

	If another frame is flipped before that vertical blank (typically
	a fast frame after a slow one), it replaces the frame waiting to
	be shown, which is then never shown. The newer frame is more up to
	date, and queueing it behind the older one would show it one
	refresh later.

	The order of screen buffers is also maintained: the buffer
	returned after SDL_Flip() holds the frame from exactly three
	SDL_Flip() calls ago.

	Xbios video treats SDL_TRIPLEBUF as SDL_DOUBLEBUF.

Xbios video:
	Video chip is detected using the _VDO cookie.
	Screen enhancers are not supported, but could be if you know how to use
	them.

	ST, STE, Mega ST, Mega STE:
		320x200x4 bits, shades of grey, available only for the purpose
		of testing SDL.
	TT:
		320x480x8 and 320x240x8 (software double-lined mode).
	Falcon:
		All modes supported by the current monitor (RVB or VGA).
		BlowUp and Centscreen: Extended modes.
		ScreenBlaster 3: Only current mode.
		Supervidel: Extended modes.
		CTPCI: Only the modes supported by XBIOS (640x480, 800x600,
			   1024x768, 1280x960, 1600x1200 in 8/16/32 bpp).
	Milan:
		Nearly identical with CTPCI driver. Works only on Milan with S3
		video card driver (which should be newer than 12.1.2000). To be
		verified.
	Any machine with NOVA video card:
		All modes with 8 bits or higher depth.
	Clones and any machine with monochrome monitor:
		Not supported.

	SDL_SWSURFACE or SDL_HWSURFACE: choose by how the program draws.

	- It prepares whole frames in its own buffer (typical for DOS ports)
	  and only copies them to the screen: use SDL_HWSURFACE, as
	  SDL_SWSURFACE would just add a second copy of every frame. Copy the
	  frame with SDL_BlitSurface (SDL_CreateRGBSurfaceFrom wraps an
	  existing buffer), which uses the fastest routine available; a plain
	  memcpy is nearly as good. A hand-written per-pixel loop is not.

	- It writes, or worse reads, individual pixels of the screen surface:
	  use SDL_SWSURFACE, so this happens in RAM instead of video memory.
	  Adding SDL_DOUBLEBUF would make it a hardware surface again, so
	  there is no double or triple buffering this way. If buffering is
	  wanted, set the video mode with SDL_HWSURFACE|SDL_TRIPLEBUF and look
	  at what comes back: a hardware surface needs a surface of your own
	  (SDL_CreateRGBSurface) to draw into, copied as in the case above; a
	  software surface is already in RAM, so draw into it directly.

	With SDL_SWSURFACE, the driver adds a buffer in RAM only where it
	helps:
	- in C2P modes (8 bits and less on ST, TT and Falcon) the program
	  already draws into SDL's chunky buffer in RAM;
	- without TT RAM or video card memory the screen itself is returned,
	  as a buffer in ST-RAM would only be slower.

Gem video:
	Automatically used if xbios not available.

	All machines:
		Only the current resolution, if 8 bits or higher depth.

Keyboard, mouse and joystick driver:
	When unset, both video drivers use XBIOS where available (TOS >= 2.x
	and/or in MagiC); otherwise XBIOS video uses IKBD and GEM video uses GEM.

	The IKBD driver hooks the ikbdsys vector from Kbdvbase() instead of the
	ACIA interrupt vector at 0x118, so MIDI interrupts keep being serviced.
	It is not available on FireTOS, whose ACIA handler never calls ikbdsys.

	With GEM video the choice only decides where keyboard events come from:
	AES message loop or XBIOS keyboard vector (which reports key
	press/release events). Mouse buttons, relative motion and the joystick
	always come from the XBIOS vectors (which are available on every
	machine).

	The AES reports key presses and their repeats but no releases, so the
	GEM driver considers a key released once its next repeat is overdue,
	using the delay and rate set in the Control Panel. A short tap is
	therefore held for at least that delay, and only the last pressed key
	repeats, so keys held together are released early.

Joypad driver:
	Available if _MCH cookie is STE or Falcon. Supports teamtap.

Timer driver:
	If you build SDL with threads using the GNU pth library and running on a
	multitasking OS , timers are supported via the pth library. Otherwise
	Timer C is used (which should be available on all machines).

Audio drivers:
	Cookies _SND, MCSN, STFA and GSXB used to detect supported audio
	capabilities.

	STE, Mega STE, TT:
		8 bits DMA (hardware access)
		STFA, MCSN or GSXB driver if installed
	Falcon:
		8 bits DMA (hardware access)
		Xbios functions
		STFA, MCSN or GSXB driver if installed
	Other machines:
		STFA, MCSN or GSXB driver if installed

	STFA driver:
		http://removers.free.fr/softs/stfa.html
	GSXB driver:
		http://assemsoft.atari.org/gsxb/
	MacSound driver:
		http://jf.omnis.ch/software/tos/
	MagicSound driver (MCSN,GSXB compatible):
		http://perso.wanadoo.fr/didierm/
	X-Sound driver (GSXB compatible):
		http://www.uni-ulm.de/~s_thuth/atari/xsound_e.html

--
Patrice Mandin <patmandin@gmail.com>
http://pmandin.atari.org/

Miro Kropacek <miro.kropacek@gmail.com>
http://mikro.atari.org/
