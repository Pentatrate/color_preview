return {
	tooltips = {
		type = "combo",
		name = "Tooltips",
		tooltips = { short = "Tooltip length when hovering" },
		values = { "long", "short", "none" },
		valueTooltips = {
			{ long = "When hovering over menu options, display a detailed tooltip", short = "Display detailed tooltip" },
			{ short = "Shorten tooltip" }
		},
		default = "long"
	},

	colorPreview = {
		type = "bool",
		name = "Color Preview",
		tooltips = { long = "Adds the ability to preview the current colors of all color channels, even while they are eased, respecting load beat as well", short = "Shows current color channel color" },
		default = true,
		off = false
	},
	buttonSize = {
		type = "float",
		name = "Button Size",
		tooltips = { short = "Size in pixels" },
		default = 20
	},
	colorEasePreview = {
		type = "bool",
		name = "Channel Preview",
		tooltips = { short = "Adds an overlay tracking bgColor, outline, noise and HoM" },
		default = true,
		off = false
	}
}
