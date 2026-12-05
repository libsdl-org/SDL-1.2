/*
    SDL - Simple DirectMedia Layer
    Copyright (C) 1997-2012 Sam Lantinga

    This library is free software; you can redistribute it and/or
    modify it under the terms of the GNU Lesser General Public
    License as published by the Free Software Foundation; either
    version 2.1 of the License, or (at your option) any later version.

    This library is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
    Lesser General Public License for more details.

    You should have received a copy of the GNU Lesser General Public
    License along with this library; if not, write to the Free Software
    Foundation, Inc., 51 Franklin St, Fifth Floor, Boston, MA  02110-1301  USA

    Sam Lantinga
    slouken@libsdl.org
*/
#include "SDL_config.h"

#ifndef _SDL_xbios_h
#define _SDL_xbios_h

#include <gem.h>

#include "SDL_stdinc.h"
#include "../SDL_sysvideo.h"

/* Hidden "this" pointer for the video functions */
#define _THIS	SDL_VideoDevice *this

#define XBIOSMODE_DOUBLELINE (1<<0)
#define XBIOSMODE_C2P (1<<1)

typedef struct
{
	Uint16 number;		/* Video mode number */
	Uint16 width;		/* Size */
	Uint16 height;
	Uint16 depth;		/* bits per plane */
	Uint16 flags;
} xbiosmode_t;

/* Private display data */
#define NUM_MODELISTS	4		/* 8, 16, 24, and 32 bits-per-pixel */

struct SDL_PrivateVideoData {
	/* Shared with SDL_geminit.c */
	short vdi_handle;			/* VDI handle */
	short bpp;					/* Colour depth */
	short old_numcolors;		/* Number of colors in saved palette */
	Uint16 old_palette[256][3];	/* Saved current palette */

	short ap_id;
	GRECT desk;					/* Desktop properties */
	SDL_bool locked;			/* AES locked for fullscreen ? */
	OBJECT *menubar;			/* Menu bar to force desktop to restore its menu bar when going from fullscreen */

	/* Exclusive to SDL_xbios.h */

	long old_video_mode;		/* Old video mode before entering SDL */
	void *old_video_base;		/* Old pointer to screen buffer */

	void *screens[3];		/* Pointers to aligned screen buffer */
	void *screensmem[3];		/* Pointers to screen buffer */
	void *shadowscreen;		/* Pointer to aligned shadow screen buffer */
	void *shadowscreenmem;		/* Pointers to shadow screen buffer */
	int frame_number;		/* Number of frame for double buffer */
	int pitch;			/* Destination line width for C2P */
	int offset;			/* Byte offset of the centred surface in a screen buffer */

	const xbiosmode_t *current;	/* Current set mode */
	int SDL_nummodes[NUM_MODELISTS];
	SDL_Rect **SDL_modelist[NUM_MODELISTS];
	xbiosmode_t **SDL_xbiosmode[NUM_MODELISTS];

	union {
		Uint16 pal16[16];
		Uint32 pal32[256];
	} palette;

	void (*listModes)(_THIS, int actually_add);	/* List video modes */
	void (*saveMode)(_THIS, SDL_PixelFormat *vformat);	/* Save mode,palette,vbase change format if needed */
	void (*setMode)(_THIS, const xbiosmode_t *new_video_mode);	/* Set mode */
	void (*restoreMode)(_THIS);	/* Restore system mode */
	void (*vsync)(_THIS);
	void (*getScreenFormat)(_THIS, int bpp, Uint32 *rmask, Uint32 *gmask, Uint32 *bmask, Uint32 *amask);	/* Get TrueColor screen format */
	int (*getLineWidth)(_THIS, const xbiosmode_t *new_video_mode, int width, int bpp);	/* Return video mode pitch */
	void (*swapVbuffers)(_THIS);	/* Swap video buffers */
	int (*allocVbuffers)(_THIS, const xbiosmode_t *new_video_mode, int num_buffers, int bufsize);	/* Allocate video buffers */
	void (*freeVbuffers)(_THIS);	/* Free video buffers */
	void (*flipVbuffers)(_THIS);	/* Show the buffer drawn into */
	void (*flipTriple)(_THIS);	/* Same with three buffers, swaps screens[2] in as the next one; NULL if not supported */

	void (*updRects)(_THIS, int numrects, SDL_Rect *rects);	/* updateRects to use when video ready */
};

/* _VDO cookie values */
enum {
	VDO_ST=0,
	VDO_STE,
	VDO_TT,
	VDO_F30,
	VDO_MILAN
};

/* Monitor types */
enum {
	MONITOR_MONO=0,
	MONITOR_TV,
	MONITOR_VGA,
	MONITOR_RGB
};

/* Hidden structure -> variables names */
#define VDI_handle			(this->hidden->vdi_handle)
#define VDI_oldnumcolors	(this->hidden->old_numcolors)
#define VDI_oldpalette		(this->hidden->old_palette)
#define GEM_ap_id			(this->hidden->ap_id)

#define SDL_nummodes		(this->hidden->SDL_nummodes)
#define SDL_modelist		(this->hidden->SDL_modelist)
#define SDL_xbiosmode		(this->hidden->SDL_xbiosmode)
#define XBIOS_oldvbase		(this->hidden->old_video_base)
#define XBIOS_oldvmode		(this->hidden->old_video_mode)
#define XBIOS_screens		(this->hidden->screens)
#define XBIOS_screensmem	(this->hidden->screensmem)
#define XBIOS_shadowscreen	(this->hidden->shadowscreen)
#define XBIOS_shadowscreenmem	(this->hidden->shadowscreenmem)
#define XBIOS_fbnum		(this->hidden->frame_number)
#define XBIOS_pitch		(this->hidden->pitch)
#define XBIOS_offset		(this->hidden->offset)
#define XBIOS_current		(this->hidden->current)

#define TT_palette		(this->hidden->palette.pal16)
#define F30_palette		(this->hidden->palette.pal32)

#define XBIOS_listModes		(this->hidden->listModes)
#define XBIOS_saveMode		(this->hidden->saveMode)
#define XBIOS_setMode		(this->hidden->setMode)
#define XBIOS_restoreMode	(this->hidden->restoreMode)
#define XBIOS_vsync		(this->hidden->vsync)
#define XBIOS_getScreenFormat	(this->hidden->getScreenFormat)
#define XBIOS_getLineWidth	(this->hidden->getLineWidth)
#define XBIOS_swapVbuffers	(this->hidden->swapVbuffers)
#define XBIOS_allocVbuffers	(this->hidden->allocVbuffers)
#define XBIOS_freeVbuffers	(this->hidden->freeVbuffers)
#define XBIOS_flipVbuffers	(this->hidden->flipVbuffers)
#define XBIOS_flipTriple	(this->hidden->flipTriple)

#define XBIOS_updRects		(this->hidden->updRects)

/*--- Functions prototypes ---*/

void SDL_XBIOS_AddMode(_THIS, int actually_add, const xbiosmode_t *modeinfo);

/* SDL_xbios_st.c */
void SDL_XBIOS_VideoInit_ST(_THIS, unsigned long cookie_cvdo);

/* SDL_xbios_tt.c */
void SDL_XBIOS_VideoInit_TT(_THIS);

/* SDL_xbios_f30.c */
void SDL_XBIOS_VideoInit_F30(_THIS);

/* SDL_xbios_v4.c */
void SDL_XBIOS_VideoInit_V4(_THIS);

/* SDL_xbios_milan.c */
void SDL_XBIOS_VideoInit_Milan(_THIS);

/* SDL_xbios_ctpci.c */
void SDL_XBIOS_VideoInit_Ctpci(_THIS);
void SDL_XBIOS_VideoInit_Firebee(_THIS);

/* SDL_xbios_nova.c */
void SDL_XBIOS_VideoInit_Nova(_THIS, void *cookie_nova);

#endif /* _SDL_xbios_h */
