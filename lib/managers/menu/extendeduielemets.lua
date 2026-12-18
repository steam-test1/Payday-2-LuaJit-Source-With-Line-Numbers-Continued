require("lib/managers/menu/ExtendedPanel")
require("lib/managers/menu/UiPlacer")
require("lib/managers/menu/ScrollablePanel")

local massive_font = tweak_data.menu.pd2_massive_font
local large_font = tweak_data.menu.pd2_large_font
local medium_font = tweak_data.menu.pd2_medium_font
local small_font = tweak_data.menu.pd2_small_font
local tiny_font = tweak_data.menu.pd2_tiny_font
local massive_font_size = tweak_data.menu.pd2_massive_font_size
local large_font_size = tweak_data.menu.pd2_large_font_size
local medium_font_size = tweak_data.menu.pd2_medium_font_size
local small_font_size = tweak_data.menu.pd2_small_font_size
local tiny_font_size = tweak_data.menu.pd2_tiny_font_size

GrowPanel = GrowPanel or class(ExtendedPanel)

-- Lines 34-48
function GrowPanel:init(parent, config)
	config = config or {}

	GrowPanel.super.init(self, parent, config)

	self._fixed_w = config.fixed_w and (config.fixed_w ~= true and config.fixed_w or config.w or parent:w())
	self._fixed_h = config.fixed_h and (config.fixed_h ~= true and config.fixed_h or config.h or parent:h())

	self:set_size(self._fixed_w or config.w or 0, self._fixed_h or config.h or 0)

	local padd_x = config.padding_x or config.padding or 0
	local padd_y = config.padding_y or config.padding or 0
	local bord_x = config.border_x or config.border or padd_x
	local bord_y = config.border_y or config.border or padd_y

	self._placer = ResizingPlacer:new(self, {
		border_x = bord_x,
		border_y = bord_y,
		padding_x = padd_x,
		padding_y = padd_y
	})
end

-- Lines 50-54
function GrowPanel:clear()
	GrowPanel.super.clear(self)
	self._placer:clear()
	self:_set_ensure_size(self._fixed_w or 0, self._fixed_h or 0)
end

-- Lines 56-58
function GrowPanel:placer()
	return self._placer
end

-- Lines 60-63
function GrowPanel:set_fixed_w(w)
	self._fixed_w = w

	self:set_w(w)
end

-- Lines 65-68
function GrowPanel:set_fixed_h(h)
	self._fixed_h = h

	self:set_h(h)
end

-- Lines 70-74
function GrowPanel:_ensure_size(w, h)
	w = math.max(self._fixed_w or w, self:w())
	h = math.max(self._fixed_h or h, self:h())

	self:_set_ensure_size(w, h)
end

-- Lines 76-78
function GrowPanel:_set_ensure_size(w, h)
	self:set_size(w, h)
end

-- Lines 81-83
function GrowPanel:row_w()
	return self:w() - self._placer._border_padding_x * 2
end

ListGrowPanel = ListGrowPanel or class(GrowPanel)

-- Lines 87-92
function ListGrowPanel:init(parent, config)
	ListGrowPanel.super.init(self, parent, config)

	self._all_items = {}
	self._current_items = {}
end

-- Lines 94-96
function ListGrowPanel:register_child(item)
	table.insert(self._all_items, item)
end

-- Lines 98-100
function ListGrowPanel:all_items()
	return self._all_items
end

-- Lines 102-104
function ListGrowPanel:current_items()
	return self._current_items
end

-- Lines 106-124
function ListGrowPanel:add_item(item, force_visible, at_index)
	if force_visible ~= nil then
		item:set_visible(force_visible)
	end

	if at_index then
		table.insert(self._all_items, at_index, item)
	else
		table.insert(self._all_items, item)
	end

	if type(item) ~= "userdata" then
		item._parent = self
	end

	self:place_items_in_order()

	return item
end

-- Lines 126-131
function ListGrowPanel:remove_item(index, reverse_sort_order)
	table.remove(self._current_items, index)
	table.remove(self._all_items, index)
	self:place_items_in_order(nil, nil, reverse_sort_order)
end

-- Lines 133-155
function ListGrowPanel:place_items_in_order(mod_placer, keep_selection, reverse_order)
	local placer = self:placer()

	placer:clear()
	self:_set_ensure_size(self._fixed_w or 0, self._fixed_h or 0)

	if mod_placer then
		mod_placer(placer)
	end

	self._current_items = {}

	for _, item in pairs(self._all_items) do
		if item:visible() then
			table.insert(self._current_items, item)
		end
	end

	if reverse_order then
		for _, item in table.reverse_ipairs(self._current_items) do
			placer:add_row(item)
		end
	else
		for _, item in pairs(self._current_items) do
			placer:add_row(item)
		end
	end
end

-- Lines 157-159
function ListGrowPanel:child_size_changed()
	self:place_items_in_order()
end

ScrollGrowPanel = ScrollGrowPanel or class(GrowPanel)

-- Lines 164-168
function ScrollGrowPanel:init(scroll, config)
	config = table.set_defaults(config, {
		use_given = true
	})

	ScrollGrowPanel.super.init(self, scroll:canvas(), config)

	self._scroll = scroll
end

-- Lines 170-174
function ScrollGrowPanel:clear()
	self._scroll:set_canvas_size(0, 0)
	ScrollGrowPanel.super.clear(self)
end

-- Lines 176-178
function ScrollGrowPanel:_set_ensure_size(w, h)
	self._scroll:set_canvas_size(w, h)
end

local ScrollablePanelExt = ScrollablePanelExt or class(ScrollablePanel)

-- Lines 186-190
function ScrollablePanelExt:init(parent_panel, name, data)
	self._scroll_padding = data and data.scrollbar_padding

	ScrollablePanelExt.super.init(self, parent_panel, name, data)
end

-- Lines 192-194
function ScrollablePanelExt:scrollbar_padding()
	return self._scroll_padding or ScrollablePanelExt.super.scrollbar_padding(self)
end

-- Lines 196-201
function ScrollablePanelExt:set_canvas_size(w, h)
	ScrollablePanelExt.super.set_canvas_size(self, w, h)

	if self.on_canvas_resized then
		self:on_canvas_resized()
	end
end

ScrollableList = ScrollableList or class(ExtendedPanel)

-- Lines 207-250
function ScrollableList:init(parent, scroll_config, canvas_config)
	scroll_config = table.set_defaults(scroll_config, {
		ignore_down_indicator = true,
		ignore_up_indicator = true,
		padding = 0,
		layer = parent:layer()
	})

	if scroll_config.horizontal then
		self._scroll = HorizontalScrollablePanel:new(parent, nil, scroll_config)
	else
		self._scroll = ScrollablePanelExt:new(parent, nil, scroll_config)
	end

	scroll_config.use_given = true

	local add_as_input = scroll_config.input

	scroll_config.input = nil

	ScrollableList.super.init(self, self._scroll:panel(), scroll_config)

	local scrollbar_padding = scroll_config.scrollbar_padding or scroll_config.padding or self._scroll:padding()

	canvas_config = canvas_config or {}

	local add_canvas = canvas_config.input or add_as_input

	canvas_config.input = nil

	if not scroll_config.horizontal then
		canvas_config.fixed_w = canvas_config.fixed_w or self._scroll._scroll_bar:left() - scrollbar_padding
	else
		canvas_config.fixed_h = canvas_config.fixed_h or self._scroll._scroll_bar:top() - scrollbar_padding
	end

	self._canvas = ScrollGrowPanel:new(self._scroll, canvas_config)

	self._scroll:set_canvas_size(canvas_config.w or canvas_config.fixed_w, canvas_config.h or canvas_config.fixed_h or 0)

	if add_canvas then
		self:add_input_component(self._canvas)
	end

	if add_as_input then
		if parent.add_input_component then
			parent:add_input_component(self)
		else
			error("Trying to add as input component on parent that doesn't have a add_input_component function")
		end
	end
end

-- Lines 252-257
function ScrollableList:resize(w, h)
	w = w or self:w()
	h = h or self:h()

	self._scroll:set_size(w, h)
end

-- Lines 259-264
function ScrollableList:resize_canvas(w, h)
	w = w or self._canvas:w()
	h = h or self._canvas:h()

	self._canvas:_set_ensure_size(w, h)
end

-- Lines 266-269
function ScrollableList:clear()
	self._canvas:clear()
end

-- Lines 271-287
function ScrollableList:mouse_moved(button, x, y)
	if not alive(self._scroll) then
		return
	end

	local h, c = self._scroll:mouse_moved(button, x, y)

	if not self._scroll:panel():inside(x, y) then
		return h, c
	end

	local hover, cursor = ScrollableList.super.mouse_moved(self, button, x, y)

	hover = hover or h
	cursor = cursor or c

	return hover, cursor
end

-- Lines 289-298
function ScrollableList:mouse_clicked(o, button, x, y)
	if not alive(self._scroll) then
		return
	end

	self._scroll:mouse_clicked(o, button, x, y)

	if not self._scroll:panel():inside(x, y) then
		return
	end

	return ScrollableList.super.mouse_clicked(self, o, button, x, y)
end

-- Lines 300-310
function ScrollableList:mouse_pressed(button, x, y)
	if not alive(self._scroll) then
		return
	end

	if self._scroll:mouse_pressed(button, x, y) then
		return true
	end

	if not self._scroll:panel():inside(x, y) then
		return
	end

	return ScrollableList.super.mouse_pressed(self, button, x, y)
end

-- Lines 312-320
function ScrollableList:mouse_released(button, x, y)
	if not alive(self._scroll) then
		return
	end

	self._scroll:mouse_released(button, x, y)

	return ScrollableList.super.mouse_released(self, button, x, y)
end

-- Lines 322-330
function ScrollableList:mouse_wheel_up(x, y)
	if not alive(self._scroll) then
		return
	end

	self._scroll:scroll(x, y, 1)

	return ScrollableList.super.mouse_wheel_up(self, x, y)
end

-- Lines 332-340
function ScrollableList:mouse_wheel_down(x, y)
	if not alive(self._scroll) then
		return
	end

	self._scroll:scroll(x, y, -1)

	return ScrollableList.super.mouse_wheel_down(self, x, y)
end

-- Lines 342-344
function ScrollableList:canvas()
	return self._canvas
end

-- Lines 346-348
function ScrollableList:scroll_item()
	return self._scroll
end

-- Lines 350-352
function ScrollableList:perform_scroll(val)
	self._scroll:perform_scroll(val, 1)
end

-- Lines 354-372
function ScrollableList:scroll_to_show(top_or_item, bottom)
	local top

	if type(top_or_item) == "table" and top_or_item.top and top_or_item.bottom then
		top = top_or_item:top()
		bottom = top_or_item:bottom()
	else
		top = top_or_item
		bottom = bottom or top_or_item
	end

	local cur = -self._canvas:y()

	if top then
		if top < cur then
			self._scroll:scroll_to(top)
		elseif bottom > cur + self._scroll:scroll_panel():h() then
			self._scroll:scroll_to(bottom - self._scroll:scroll_panel():h())
		end
	end
end

-- Lines 374-376
function ScrollableList:scroll_to_show_item_at_world(item, world_y)
	self._scroll:perform_scroll(world_y - item:world_y(), 1)
end

-- Lines 380-395
function ScrollableList:add_lines_and_static_down_indicator(layer)
	local box = BoxGuiObject:new(self:scroll_item():scroll_panel(), {
		w = self:canvas():w(),
		sides = {
			1,
			1,
			2,
			0
		},
		layer = layer
	})
	local down_no_scroll = BoxGuiObject:new(box._panel, {
		sides = {
			0,
			0,
			0,
			1
		},
		layer = layer
	})
	local down_scroll = BoxGuiObject:new(box._panel, {
		sides = {
			0,
			0,
			0,
			2
		},
		layer = layer
	})

	-- Lines 387-391
	local function update_down_indicator()
		local indicate = self:scroll_item()._scroll_bar:visible()

		down_no_scroll:set_visible(not indicate)
		down_scroll:set_visible(indicate)
	end

	update_down_indicator()

	self._scroll.on_canvas_resized = update_down_indicator
end

ScrollItemList = ScrollItemList or class(ScrollableList)

-- Lines 401-412
function ScrollItemList:init(parent, scroll_config, canvas_config)
	ScrollItemList.super.init(self, parent, scroll_config, canvas_config)

	self._input_focus = scroll_config.input_focus
	self._click_selection = scroll_config.click_selection or false
	self._allow_deselect = scroll_config.allow_deselect or false
	self._on_selected_callback = scroll_config.on_selected_callback
	self._on_hovered_callback = scroll_config.on_hovered_callback
	self._all_items = {}
	self._current_items = {}
end

-- Lines 414-419
function ScrollItemList:clear()
	self._all_items = {}
	self._current_items = {}
	self._selected_item = nil

	ScrollItemList.super.clear(self)
end

-- Lines 421-423
function ScrollItemList:all_items()
	return self._all_items
end

-- Lines 425-427
function ScrollItemList:items()
	return self._current_items
end

-- Lines 429-431
function ScrollItemList:set_input_focus(state)
	self._input_focus = state
end

-- Lines 434-436
function ScrollItemList:input_focus()
	return self:allow_input() and self._input_focus or self._scroll:grabbed_scroll_bar()
end

-- Lines 438-462
function ScrollItemList:mouse_moved(button, x, y)
	if self._scroll:grabbed_scroll_bar() then
		return self._scroll:mouse_moved(button, x, y)
	end

	if self:inside(x, y) then
		local used, pointer

		for k, v in pairs(self._current_items) do
			if v:inside(x, y) then
				if self._click_selection and self._hovered_item ~= v then
					self:hover_item(v)
				elseif self._selected_item ~= v and not self._click_selection then
					self:select_item(v)
				end

				return
			end
		end

		if used then
			return used, pointer
		end
	end

	return ScrollItemList.super.mouse_moved(self, button, x, y)
end

-- Lines 464-480
function ScrollItemList:mouse_pressed(button, x, y)
	if self:inside(x, y) then
		for k, v in pairs(self._current_items) do
			if v:inside(x, y) then
				if self._allow_deselect and self._selected_item == v then
					v = nil
				end

				if self._selected_item ~= v and self._click_selection then
					self:select_item(v)
				end

				break
			end
		end
	end

	return ScrollItemList.super.mouse_pressed(self, button, x, y)
end

-- Lines 482-491
function ScrollItemList:special_btn_pressed(button)
	if button == Idstring("continue") then
		if self._click_selection and self._selected_item ~= self._hovered_item then
			self:select_item(self._hovered_item)
		elseif self._selected_item and self._selected_item._trigger then
			return self._selected_item:_trigger()
		end
	end

	return ScrollItemList.super.special_btn_pressed(self, button)
end

-- Lines 494-498
function ScrollItemList:_on_selected_changed(selected)
	if self._on_selected_callback then
		self._on_selected_callback(selected)
	end
end

-- Lines 500-504
function ScrollItemList:_on_hovered_changed(hovered)
	if self._on_hovered_callback then
		self._on_hovered_callback(hovered)
	end
end

-- Lines 506-508
function ScrollItemList:set_selected_callback(func)
	self._on_selected_callback = func
end

-- Lines 510-512
function ScrollItemList:set_hovered_callback(func)
	self._on_hovered_callback = func
end

-- Lines 514-520
function ScrollItemList:selected_index()
	for index, item in ipairs(self._current_items) do
		if item == self._selected_item then
			return index
		end
	end
end

-- Lines 522-524
function ScrollItemList:selected_item()
	return self._selected_item
end

-- Lines 526-528
function ScrollItemList:select_index(index)
	self:select_item(self._current_items[index])
end

-- Lines 530-551
function ScrollItemList:move_selection(move)
	if not self._selected_item then
		self:select_index(1)
	else
		local index = table.index_of(self._current_items, self._selected_item)
		local new_index = (index - 1 + move) % #self._current_items + 1

		if self._current_items[new_index].skip_selection and self._current_items[new_index]:skip_selection() then
			if new_index == #self._current_items or new_index == 1 then
				return
			else
				self:move_selection(move + math.sign(move))
			end
		else
			self:select_index(new_index)
		end
	end

	if self._selected_item then
		self:scroll_to_show(self._selected_item)
	end
end

-- Lines 553-578
function ScrollItemList:select_item(item, scroll_to)
	if item == self._selected_item then
		return
	end

	if self._selected_item then
		local select_func = self._selected_item.set_selected or self._selected_item.set_hover

		if select_func then
			select_func(self._selected_item, false)

			self._selected_item = nil
		end
	end

	if item then
		local select_func = item.set_selected or item.set_hover

		if select_func then
			self._selected_item = item

			select_func(item, true)

			if scroll_to then
				self:scroll_to_show(item)
			end
		end
	end

	self:_on_selected_changed(item)
end

-- Lines 580-604
function ScrollItemList:hover_item(item, scroll_to)
	if item == self._hovered_item then
		return
	end

	if self._hovered_item then
		if self._hovered_item.set_hover then
			self._hovered_item:set_hover(false)
		end

		self._hovered_item = nil
	end

	if item then
		self._hovered_item = item

		if item.set_hover then
			item:set_hover(true)
		end

		if scroll_to then
			self:scroll_to_show(item)
		end
	end

	self:_on_hovered_changed(item)
end

-- Lines 607-637
function ScrollItemList:add_item(item, force_visible, at_index)
	if force_visible ~= nil then
		item:set_visible(force_visible)
	end

	if item:visible() then
		self._canvas:placer():add_row(item)

		if at_index then
			table.insert(self._current_items, at_index, item)
		else
			table.insert(self._current_items, item)
		end
	end

	if at_index then
		table.insert(self._all_items, at_index, item)
	else
		table.insert(self._all_items, item)
	end

	if type(item) ~= "userdata" then
		item._parent = self
	end

	if item.allow_input then
		self:add_input_component(item)
	end

	return item
end

-- Lines 639-644
function ScrollItemList:remove_item(index, reverse_sort_order)
	table.remove(self._current_items, index)
	table.remove(self._all_items, index)
	self:place_items_in_order(nil, nil, reverse_sort_order)
end

-- Lines 646-650
function ScrollItemList:move_up()
	if not self:input_focus() then
		return
	end

	self:move_selection(-1)

	return true
end

-- Lines 652-656
function ScrollItemList:move_down()
	if not self:input_focus() then
		return
	end

	self:move_selection(1)

	return true
end

-- Lines 659-665
function ScrollItemList:sort_items(sort_function, mod_placer, keep_selection)
	table.sort(self._current_items, sort_function)
	table.sort(self._all_items, sort_function)
	self:place_items_in_order(mod_placer, keep_selection)
end

-- Lines 667-689
function ScrollItemList:place_items_in_order(mod_placer, keep_selection, reverse_order)
	local placer = self._canvas:placer()

	placer:clear()

	if mod_placer then
		mod_placer(placer)
	end

	local w_y = self._selected_item and self._selected_item:world_y()

	if reverse_order then
		for _, item in table.reverse_ipairs(self._current_items) do
			placer:add_row(item)
		end
	else
		for _, item in ipairs(self._current_items) do
			placer:add_row(item)
		end
	end

	if not keep_selection and self._selected_item then
		self:select_index(1)
	elseif self._selected_item and w_y then
		self:scroll_to_show_item_at_world(self._selected_item, w_y)
	end
end

-- Lines 692-723
function ScrollItemList:filter_items(filter_function, mod_start, keep_selection)
	local placer = self._canvas:placer()

	placer:clear()
	self._canvas:set_size(0, 0)

	if mod_start then
		mod_start(placer, self._canvas)
	end

	local w_y = self._selected_item and self._selected_item:world_y()

	self._current_items = {}

	for _, item in ipairs(self._all_items) do
		if filter_function(item) then
			item:set_visible(true)
			placer:add_row(item)
			table.insert(self._current_items, item)
		else
			item:set_visible(false)
		end
	end

	if #self._current_items == 0 and #self._all_items > 0 then
		placer:add_row(self._all_items[1])
		placer:clear()
	end

	if self._selected_item and not self._selected_item:visible() or not keep_selection then
		self:select_index(1)
	elseif self._selected_item and w_y then
		self:scroll_to_show_item_at_world(self._selected_item, w_y)
	end
end

-- Lines 725-727
function ScrollItemList:child_size_changed()
	self:place_items_in_order(nil, true)
end

HorizontalScrollItemList = HorizontalScrollItemList or class(ScrollItemList)

-- Lines 732-735
function HorizontalScrollItemList:init(parent, scroll_config, canvas_config)
	HorizontalScrollItemList.super.init(self, parent, scroll_config, canvas_config)
end

-- Lines 737-749
function HorizontalScrollItemList:add_item(item, force_visible)
	if force_visible ~= nil then
		item:set_visible(force_visible)
	end

	if item:visible() then
		self._canvas:placer():add_right(item)
		table.insert(self._current_items, item)
	end

	table.insert(self._all_items, item)

	return item
end

-- Lines 751-766
function HorizontalScrollItemList:add_lines_and_static_down_indicator()
	local box = BoxGuiObject:new(self:scroll_item():scroll_panel(), {
		layer = 5,
		h = self:canvas():h(),
		sides = {
			2,
			2,
			1,
			1
		}
	})
end

-- Lines 768-786
function HorizontalScrollItemList:scroll_to_show(left_or_item, right)
	local left

	if type(left_or_item) == "table" and left_or_item.left and left_or_item.right then
		left = left_or_item:left()
		right = left_or_item:right()
	else
		left = left_or_item
		right = right or left_or_item
	end

	local cur = -self._canvas:x()

	if left then
		if left < cur then
			self._scroll:scroll_to(left)
		elseif right > cur + self._scroll:scroll_panel():w() then
			self._scroll:scroll_to(right - self._scroll:scroll_panel():w())
		end
	end
end

-- Lines 788-790
function HorizontalScrollItemList:scroll_to_show_item_at_world(item, world_x)
	self._scroll:perform_scroll(world_x - item:world_x(), 1)
end

-- Lines 793-813
function HorizontalScrollItemList:sort_items(sort_function, mod_placer, keep_selection)
	table.sort(self._current_items, sort_function)
	table.sort(self._all_items, sort_function)

	local placer = self._canvas:placer()

	placer:clear()

	if mod_placer then
		mod_placer(placer)
	end

	local w_x = self._selected_item and self._selected_item:world_x()

	for _, item in ipairs(self._current_items) do
		placer:add_right(item)
	end

	if not keep_selection and self._selected_item then
		self:select_index(1)
	elseif self._selected_item and w_x then
		self:scroll_to_show_item_at_world(self._selected_item, w_x)
	end
end

GridScrollItemList = GridScrollItemList or class(ScrollItemList)

-- Lines 819-823
function GridScrollItemList:init(parent, scroll_config, canvas_config)
	self._current_col_i = 0
	self._cols = canvas_config.cols

	GridScrollItemList.super.init(self, parent, scroll_config, canvas_config)
end

-- Lines 825-844
function GridScrollItemList:add_item(item, force_visible)
	if force_visible ~= nil then
		item:set_visible(force_visible)
	end

	if item:visible() then
		if self._current_col_i < self._cols then
			self._canvas:placer():add_right(item)

			self._current_col_i = self._current_col_i + 1
		else
			self._canvas:placer():add_row(item)

			self._current_col_i = 1
		end

		table.insert(self._current_items, item)
	end

	table.insert(self._all_items, item)

	return item
end

-- Lines 846-849
function GridScrollItemList:clear()
	self._current_col_i = 0

	GridScrollItemList.super.clear(self)
end

-- Lines 851-872
function GridScrollItemList:move_selection(move_x, move_y)
	if not self._selected_item then
		self:select_index(1)
	else
		local index = table.index_of(self._current_items, self._selected_item)
		local new_index = index + move_x + move_y * self._cols

		new_index = math.clamp(new_index, 1, #self._current_items)

		if self._current_items[new_index].skip_selection and self._current_items[new_index]:skip_selection() then
			if new_index == #self._current_items or new_index == 1 then
				return
			else
				self:move_selection(move_x + math.sign(move_x))
			end
		else
			self:select_index(new_index)
		end
	end

	if self._selected_item then
		self:scroll_to_show(self._selected_item)
	end
end

-- Lines 874-878
function GridScrollItemList:move_up()
	if not self:input_focus() then
		return
	end

	self:move_selection(0, -1)

	return true
end

-- Lines 880-884
function GridScrollItemList:move_down()
	if not self:input_focus() then
		return
	end

	self:move_selection(0, 1)

	return true
end

-- Lines 886-890
function GridScrollItemList:move_left()
	if not self:input_focus() then
		return
	end

	self:move_selection(-1, 0)

	return true
end

-- Lines 892-896
function GridScrollItemList:move_right()
	if not self:input_focus() then
		return
	end

	self:move_selection(1, 0)

	return true
end

ListItem = ListItem or class(ExtendedPanel)

-- Lines 903-908
function ListItem:init(panel, config)
	ListItem.super.init(self, panel, config)

	self._on_selected_changed_callback = config.on_selected_changed_callback
	self._on_hover_changed_callback = config.on_hover_changed_callback
end

-- Lines 910-912
function ListItem:set_selected_changed_callback(func)
	self._on_selected_changed_callback = func
end

-- Lines 914-916
function ListItem:set_hover_changed_callback(func)
	self._on_hover_changed_callback = func
end

-- Lines 918-925
function ListItem:_selected_changed(state)
	if self._select_panel then
		self._select_panel:set_visible(state)
	end

	if self._on_selected_changed_callback then
		self._on_selected_changed_callback(state)
	end
end

-- Lines 927-935
function ListItem:set_selected(state)
	if self._selected == state then
		return
	end

	self._selected = state

	self:_selected_changed(state)

	local _ = state and managers.menu_component:post_event("highlight")
end

-- Lines 937-944
function ListItem:_hover_changed(state)
	if self._hover_panel then
		self._hover_panel:set_visible(state)
	end

	if self._on_hover_changed_callback then
		self._on_hover_changed_callback(state)
	end
end

-- Lines 946-954
function ListItem:set_hover(state)
	if self._hover == state then
		return
	end

	self._hover = state

	self:_hover_changed(state)

	local _ = state and managers.menu_component:post_event("highlight")
end

BaseButton = BaseButton or class(ExtendedPanel)

-- Lines 965-972
function BaseButton:init(parent, config)
	config = table.set_defaults(config, {
		input = true
	})

	BaseButton.super.init(self, parent, config)

	self._binding = config.binding and Idstring(config.binding)
	self._enabled = config.enabled == nil and true or config.enabled
	self._hover = false
end

-- Lines 974-976
function BaseButton:set_hover_changed_callback(func)
	self._on_hover_changed_callback = func
end

-- Lines 978-985
function BaseButton:set_enabled(state)
	if self._enabled == state then
		return
	end

	self._enabled = state

	self:_enabled_changed(state)
end

-- Lines 987-988
function BaseButton:_enabled_changed(state)
	return
end

-- Lines 990-991
function BaseButton:_hover_changed(state)
	return
end

-- Lines 993-994
function BaseButton:_trigger()
	return
end

-- Lines 996-998
function BaseButton:allow_input()
	return self._enabled and BaseButton.super.allow_input(self)
end

-- Lines 1000-1008
function BaseButton:set_hover(hover)
	if hover ~= self._hover then
		if self._on_hover_changed_callback then
			self:_on_hover_changed_callback(hover)
		end

		self._hover = hover

		self:_hover_changed(hover)
	end
end

-- Lines 1010-1020
function BaseButton:mouse_moved(o, x, y)
	local hover = self:inside(x, y)

	if self._hover ~= hover then
		self:set_hover(hover)
	end

	if hover then
		return true, "link"
	end
end

-- Lines 1022-1027
function BaseButton:mouse_clicked(o, button, x, y)
	if button == Idstring("0") and self:inside(x, y) then
		self:_trigger()

		return true
	end
end

-- Lines 1029-1034
function BaseButton:special_btn_pressed(button)
	if button == self._binding then
		self:_trigger()

		return true
	end
end

TextButton = TextButton or class(BaseButton)

-- Lines 1047-1081
function TextButton:init(parent, text_config, func, panel_config)
	panel_config = table.set_defaults(panel_config, {
		binding = text_config.binding
	})

	TextButton.super.init(self, parent, panel_config)

	text_config = table.set_defaults(text_config, {
		font = large_font,
		font_size = small_font_size
	})
	self._normal_color = text_config.normal_color or text_config.color or tweak_data.screen_colors.button_stage_3
	self._hover_color = text_config.hover_color or text_config.color or tweak_data.screen_colors.button_stage_2
	self._disabled_color = text_config.disabled_color or tweak_data.menu.default_disabled_text_color
	text_config.color = self._normal_color

	if text_config.text_id and text_config.binding then
		text_config.text = managers.localization:text(text_config.text_id, {
			MY_BTN = managers.localization:btn_macro(text_config.binding, true)
		})

		if not text_config.no_upper_case then
			text_config.text = text_config.text:upper()
		end

		text_config.text_id = nil
	end

	self._text = self:fine_text(text_config)
	self._trigger = func or function()
		return
	end
	self._is_fixed = panel_config.fixed_size

	if not panel_config.fixed_size then
		self._panel:set_size(self._text:rightbottom())
	end

	self:_enabled_changed(self._enabled)
end

-- Lines 1083-1085
function TextButton:_enabled_changed(state)
	self._text:set_color(state and self._normal_color or self._disabled_color)
end

-- Lines 1087-1092
function TextButton:_hover_changed(hover)
	self._text:set_color(hover and self._hover_color or self._normal_color)

	if hover then
		managers.menu_component:post_event("highlight")
	end
end

-- Lines 1094-1101
function TextButton:set_text(text)
	self._text:set_text(text)
	self.make_fine_text(self._text)

	if not self._is_fixed then
		self:set_size(self._text:rightbottom())
	end
end

IconButton = IconButton or class(BaseButton)

-- Lines 1112-1127
function IconButton:init(parent, icon_config, func)
	IconButton.super.init(self, parent, {
		binding = icon_config.binding
	}, func)

	self._select_panel = ExtendedPanel:new(self)
	self._normal_color = icon_config.normal_color or icon_config.color
	self._hover_color = icon_config.hover_color or icon_config.color or self._normal_color
	self._disabled_color = icon_config.disabled_color or self._normal_color
	self._button = self._select_panel:bitmap(icon_config)

	self:_set_color(self._normal_color)

	self._trigger = func or function()
		return
	end

	self:set_size(self._button:size())
end

-- Lines 1129-1133
function IconButton:_set_color(col)
	if col then
		self._button:set_color(col)
	end
end

-- Lines 1135-1137
function IconButton:icon()
	return self._button
end

-- Lines 1139-1141
function IconButton:_hover_changed(hover)
	self:_set_color(hover and self._hover_color or self._normal_color)
end

-- Lines 1143-1145
function IconButton:_enabled_changed(state)
	self:_set_color(state and self._normal_color or self._disabled_color)
end

ToggleButton = ToggleButton or class(BaseButton)

-- Lines 1156-1170
function ToggleButton:init(parent, toggle_config, panel_config, func)
	panel_config = table.set_defaults(panel_config, {
		binding = toggle_config.binding
	})

	ToggleButton.super.init(self, parent, panel_config)

	self._select_panel = ExtendedPanel:new(self)
	self._active_state = toggle_config.initial_state
	self._button = self._select_panel:bitmap({
		texture = "guis/textures/menu_tickbox",
		texture_rect = {
			self._active_state and 24 or 0,
			0,
			24,
			24
		}
	})
	self._toggle_trigger = func or function(state)
		return
	end
	self._normal_color = toggle_config.normal_color or toggle_config.color or tweak_data.screen_colors.button_stage_3
	self._hover_color = toggle_config.hover_color or toggle_config.color or tweak_data.screen_colors.button_stage_2
	self._disabled_color = toggle_config.disabled_color or toggle_config.color or tweak_data.screen_colors.achievement_grey

	self._button:set_color(self._normal_color)
	self:set_size(self._button:size())
end

-- Lines 1172-1175
function ToggleButton:_trigger()
	self:set_state(not self._active_state)
	self:_toggle_trigger(self._active_state)
end

-- Lines 1177-1178
function ToggleButton:_toggle_trigger(state)
	return
end

-- Lines 1180-1183
function ToggleButton:set_state(state)
	self._active_state = state

	self:_update_toggle()
end

-- Lines 1185-1187
function ToggleButton:get_state()
	return self._active_state
end

-- Lines 1189-1191
function ToggleButton:_update_toggle()
	self._button:set_image("guis/textures/menu_tickbox", self._active_state and 24 or 0, 0, 24, 24)
end

-- Lines 1193-1198
function ToggleButton:_hover_changed(hover)
	self._button:set_color(hover and self._hover_color or self._normal_color)

	if hover then
		managers.menu_component:post_event("highlight")
	end
end

-- Lines 1200-1202
function ToggleButton:_enabled_changed(state)
	self._button:set_color(state and self._normal_color or self._disabled_color)
end

CompositeButton = CompositeButton or class(BaseButton)

-- Lines 1212-1228
function CompositeButton:init(parent, composite_button_config, panel_config, func)
	composite_button_config = composite_button_config or {}
	panel_config = table.set_defaults(panel_config, {
		binding = composite_button_config.binding
	})

	CompositeButton.super.init(self, parent, panel_config)

	self._child_list = {}
	self._trigger_func = composite_button_config.trigger_func or func or function()
		return
	end
	self._normal_color = composite_button_config.normal_color or composite_button_config.color or tweak_data.screen_colors.button_stage_3
	self._hover_color = composite_button_config.hover_color or composite_button_config.color or tweak_data.screen_colors.button_stage_2
	self._disabled_color = composite_button_config.disabled_color or composite_button_config.color or tweak_data.screen_colors.achievement_grey
	self._rect = self:rect()

	self._rect:set_color(self._normal_color)
	self._rect:set_alpha(0)
end

-- Lines 1230-1241
function CompositeButton:_hover_changed(hover)
	self._rect:set_color(hover and self._hover_color or self._normal_color)
	self._rect:set_alpha(hover and 0.25 or 0)

	for _, item in pairs(self._child_list) do
		item:_hover_changed(hover)
	end

	if hover then
		managers.menu_component:post_event("highlight")
	end
end

-- Lines 1243-1248
function CompositeButton:_trigger()
	self:_trigger_func()

	for _, item in pairs(self._child_list) do
		item:_trigger()
	end
end

-- Lines 1250-1255
function CompositeButton:_enabled_changed(state)
	self._rect:set_color(state and self._normal_color or self._disabled_color)

	for _, item in pairs(self._child_list) do
		item:_enabled_changed(state)
	end
end

-- Lines 1257-1260
function CompositeButton:register_child(item)
	table.insert(self._child_list, item)

	return item
end

TextCompositeButton = TextCompositeButton or class(CompositeButton)

-- Lines 1265-1289
function TextCompositeButton:init(parent, composite_button_config, panel_config, func)
	TextCompositeButton.super.init(self, parent, composite_button_config, panel_config, func)

	local text_config = table.set_defaults(composite_button_config.text_config, {
		text = composite_button_config.text or not composite_button_config.text_id and "ERROR" or nil,
		text_id = composite_button_config.text_id
	})

	if not managers.menu:is_pc_controller() then
		text_config.normal_color = tweak_data.screen_colors.text
	end

	self._text = TextButton:new(self, text_config)

	if composite_button_config.text_align == "right" then
		self._text:set_right(self:right())
	elseif composite_button_config.text_align == "center" then
		self._text:set_center_x(self:w() / 2)
	end

	if not panel_config.h then
		self:set_h(self._text:h())
		self._rect:set_h(self._text:h())
	end

	self:register_child(self._text)
end

-- Lines 1291-1293
function TextCompositeButton:set_text(text)
	self._text:set_text(text)
end

local MOUSEOVER_COLOR = tweak_data.screen_colors.button_stage_2
local BUTTON_COLOR = tweak_data.screen_colors.button_stage_3

CollapsibleListItem = CollapsibleListItem or class(ListItem)

-- Lines 1300-1353
function CollapsibleListItem:init(parent, config)
	CollapsibleListItem.super.init(self, parent, config or {})

	self._content_panel = ExtendedPanel:new(self, {
		h = small_font_size
	})
	self._bg = self._content_panel:rect({
		alpha = 0.1,
		layer = 100,
		color = BUTTON_COLOR
	})
	self._press_callback = config.press_callback
	self._text = self._content_panel:text({
		layer = 100,
		name = "text",
		x = 10,
		font = large_font,
		font_size = small_font_size,
		color = BUTTON_COLOR,
		text = config.text
	})

	self._text:set_center_y(self._content_panel:center_y())

	self._icon = self._content_panel:bitmap({
		h = 20,
		layer = 100,
		texture = "guis/textures/scrollarrow",
		w = 20,
		color = BUTTON_COLOR
	})

	self._icon:set_center_y(self._content_panel:center_y())
	self._icon:set_right(self._content_panel:right() - 5)

	local padding_x = config.padding_x or 16

	self._canvas = ExtendedPanel:new(self, {
		input = true,
		name = "canvas",
		visible = false,
		x = padding_x,
		w = config.canvas_w or self:w() - padding_x * 2,
		h = config.canvas_h,
		y = self._content_panel:bottom()
	})
	self._open = config.open or false

	self:set_open(self._open)
end

-- Lines 1355-1357
function CollapsibleListItem:set_text(text)
	self._text:set_text(text)
end

-- Lines 1359-1361
function CollapsibleListItem:canvas()
	return self._canvas
end

-- Lines 1363-1372
function CollapsibleListItem:update_size()
	self._panel:set_h(self._content_panel:h())

	if self._open then
		self._panel:set_h(self._panel:h() + self._canvas:h())
	end

	if self._parent and self._parent.child_size_changed then
		self._parent:child_size_changed()
	end
end

-- Lines 1374-1380
function CollapsibleListItem:_selected_changed(state)
	CollapsibleListItem.super._selected_changed(self, state)
	self._text:set_color(state and MOUSEOVER_COLOR or BUTTON_COLOR)
	self._icon:set_color(state and MOUSEOVER_COLOR or BUTTON_COLOR)
	self._bg:set_alpha(state and 0.4 or 0)
end

-- Lines 1382-1384
function CollapsibleListItem:inside(x, y)
	return self._bg:inside(x, y)
end

-- Lines 1386-1394
function CollapsibleListItem:mouse_pressed(button, x, y)
	if self._content_panel:inside(x, y) then
		self:confirm_pressed()

		self._ignore_mouse_clicked_once = true

		return
	end

	return CollapsibleListItem.super.mouse_pressed(self, button, x, y)
end

-- Lines 1396-1403
function CollapsibleListItem:mouse_clicked(o, button, x, y)
	if self._ignore_mouse_clicked_once then
		self._ignore_mouse_clicked_once = false

		return
	end

	return CollapsibleListItem.super.mouse_clicked(self, o, button, x, y)
end

-- Lines 1405-1419
function CollapsibleListItem:confirm_pressed()
	if not self._selected and not self._hover then
		return
	end

	local open = not self._open

	if self._press_callback then
		self._press_callback(open)
	end

	self:set_open(open)

	return CollapsibleListItem.super.confirm_pressed(self)
end

-- Lines 1421-1426
function CollapsibleListItem:set_open(state)
	self._open = state

	self._icon:set_rotation(self._open and 180 or 0)
	self._canvas:set_visible(self._open)
	self:update_size()
end

ProgressBar = ProgressBar or class(ExtendedPanel)

-- Lines 1437-1486
function ProgressBar:init(parent, config, progress)
	ProgressBar.super.init(self, parent, config)

	config = config or {}
	self._max = config.max or 1
	self._back_color = config.back_config and config.back_config.color or config.back_color or Color.black
	self._progress_color = config.progress_config and config.progress_config.color or config.progress_color or Color.white
	self._back = self:rect(config.back_config or {
		color = self._back_color
	})
	self._progress = self:rect(config.progress_config or {
		w = 0,
		color = self._progress_color
	})

	if config.edges then
		local h = self:h() * 1.6
		local y = -(h - self:h()) / 2

		if config.edges ~= "both" then
			h = self:h() * 1.3
		end

		if config.edges == "down" then
			y = 0
		end

		self._edges = {}
		self._edges.left = self:rect({
			rotation = 360,
			w = 3,
			color = self._back_color,
			h = h,
			y = y
		})

		self._edges.left:set_right(0)

		self._edges.right = self:rect({
			rotation = 360,
			w = 3,
			color = self._back_color,
			h = h,
			y = y
		})

		self._edges.right:set_x(self:w())
	end

	self._at = 0

	if progress then
		self:set_progress(progress)
	end
end

-- Lines 1488-1490
function ProgressBar:max()
	return self._max
end

-- Lines 1493-1503
function ProgressBar:set_progress(v)
	self._at = math.clamp(v, 0, self._max)

	self._progress:set_w(self._back:w() * self._at / self._max)

	if self._edges then
		self._edges.left:set_color(self._at > 0 and self._progress_color or self._back_color)
		self._edges.right:set_color(self._at >= self._max and self._progress_color or self._back_color)
	end

	return self._at
end

-- Lines 1506-1511
function ProgressBar:set_max(v, dont_scale_current)
	local current = dont_scale_current and self._at or self._at / self._max * v

	self._max = v

	self:set_progress(current)
end

TextProgressBar = TextProgressBar or class(ProgressBar)

-- Lines 1526-1550
function TextProgressBar:init(parent, config, text_config, progress)
	TextProgressBar.super.init(self, parent, config)

	text_config = text_config or {}
	self._on_back_color = text_config.on_back_color or text_config.color or self._progress_color
	self._on_progress_color = text_config.on_progress_color or text_config.color or self._back_color

	if config.percent ~= nil then
		self._percentage = config.percent
	else
		self._percentage = not config.max
	end

	self._to_text_func = config.format_func or self._percentage and self._percentage_format or self._normal_format
	text_config.text = text_config.text or self._percentage and " 0% " or string.format(" 0 / %d ", self._max)
	text_config.color = text_config.color or self._on_back_color
	text_config.layer = text_config.layer or self._progress:layer() + 1
	self._text = self:fine_text(text_config)

	self._text:set_center_y(self._back:center_y())

	if progress then
		self:set_progress(progress)
	end
end

-- Lines 1552-1555
function TextProgressBar:_percentage_format()
	local num = self._at / self._max * 100

	return string.format(" %d%% ", num)
end

-- Lines 1557-1559
function TextProgressBar:_normal_format()
	return string.format(" %d / %d ", self._at, self._max)
end

-- Lines 1561-1580
function TextProgressBar:set_progress(v)
	TextProgressBar.super.set_progress(self, v)

	local at = self._progress:right()
	local max = self._back:right()

	self._text:set_text(self:_to_text_func(self._at, self._max))
	self.make_fine_text(self._text)
	self._text:set_left(at)

	local col = self._on_back_color

	if max < self._text:right() then
		col = self._on_progress_color

		self._text:set_right(at)
	end

	self._text:set_color(col)

	return self._at
end

SpecialButtonBinding = SpecialButtonBinding or class()

-- Lines 1586-1595
function SpecialButtonBinding:init(binding, func, add_to_panel)
	self._binding = Idstring(binding)
	self._on_trigger = func or function()
		return
	end
	self._enabled = true

	if add_to_panel then
		add_to_panel:add_input_component(self)
	end
end

-- Lines 1597-1599
function SpecialButtonBinding:allow_input()
	return self._enabled
end

-- Lines 1601-1606
function SpecialButtonBinding:special_btn_pressed(button)
	if button == self._binding then
		self._on_trigger()

		return true
	end
end

-- Lines 1608-1610
function SpecialButtonBinding:set_enabled(state)
	self._enabled = state
end

ButtonLegendsBar = ButtonLegendsBar or class(GrowPanel)
ButtonLegendsBar.PADDING = 10

-- Lines 1644-1656
function ButtonLegendsBar:init(panel, config, panel_config)
	panel_config = table.set_defaults(panel_config, {
		border = 0,
		input = true,
		padding_y = 0,
		w = panel:w(),
		padding = self.PADDING
	})
	panel_config = table.set_defaults(panel_config, {
		fixed_w = panel_config.w
	})

	ButtonLegendsBar.super.init(self, panel, panel_config)

	self._text_config = table.set_defaults(config, {
		font = small_font,
		font_size = small_font_size
	})
	self._wrap = panel_config.wrap
	self._legends_only = self._text_config.no_buttons or not panel_config.input or not managers.menu:is_pc_controller()
	self._items = {}
	self._lookup = {}
end

-- Lines 1658-1680
function ButtonLegendsBar:add_item(data, id, dont_update)
	if type(data) == "string" then
		local text = managers.localization:exists(data) and managers.localization:to_upper_text(data) or data

		table.insert(self._items, self:_create_legend(nil, text))
	else
		local macro_name = data.macro_name or "MY_BTN"
		local text = data.text or managers.localization:to_upper_text(data.text_id, {
			[macro_name] = managers.localization:btn_macro(data.binding, true) or ""
		})
		local item

		if data.func and not self._legends_only then
			table.insert(self._items, self:_create_btn(data, text))
		else
			table.insert(self._items, self:_create_legend(data, text))
		end
	end

	if id or data.id then
		self._lookup[id or data.id] = #self._items
	end

	if dont_update or data.enabled == false then
		return
	end

	self:_update_items()
end

-- Lines 1682-1692
function ButtonLegendsBar:_create_btn(data, text)
	local config = clone(self._text_config)

	config.text = text
	config.binding = data.binding

	local button = TextButton:new(self, config, data.func)

	button:set_visible(false)

	local item = {
		button = true,
		item = button,
		enabled = data.enabled ~= false,
		force_break = data.force_break
	}

	return item
end

-- Lines 1694-1708
function ButtonLegendsBar:_create_legend(data, text)
	data = data or {}

	local config = data.config or clone(self._text_config)

	config.text = text

	local text = self:fine_text(config)

	text:set_visible(false)

	local item = {
		text = true,
		item = text,
		enabled = data.enabled ~= false,
		force_break = data.force_break
	}

	if data.binding and data.func then
		item.listener = SpecialButtonBinding:new(data.binding, data.func, self)
	end

	return item
end

-- Lines 1710-1716
function ButtonLegendsBar:add_items(list)
	for k, v in pairs(list) do
		self:add_item(v, nil, true)
	end

	self:_update_items()
end

-- Lines 1718-1725
function ButtonLegendsBar:set_item_enabled(id_or_pos, state)
	local id = type(id_or_pos) == "number" and id_or_pos or self._lookup[id_or_pos]
	local data = self._items[id]

	if data and data.enabled ~= state then
		data.enabled = state

		self:_update_items()
	end
end

-- Lines 1727-1750
function ButtonLegendsBar:_update_items()
	local placer = self:placer()

	placer:clear()
	placer:set_start(self:w(), 0)
	self:set_size(0, 0)

	for _, v in pairs(self._items) do
		v.item:set_visible(v.enabled)

		if v.force_break and not placer:is_first_in_row() then
			placer:new_row()
		end

		if v.enabled then
			placer:add_left(v.item)

			if self._wrap and v.item:left() < 0 and not placer:is_first_in_row() then
				placer:new_row()
				placer:add_left(v.item)
			end
		end

		if v.listener then
			v.listener:set_enabled(v.enabled)
		end
	end
end

TextLegendsBar = TextLegendsBar or class(ButtonLegendsBar)
TextLegendsBar.SEPERATOR = "  |  "

-- Lines 1757-1763
function TextLegendsBar:init(panel, config, panel_config)
	TextLegendsBar.super.init(self, panel, config, panel_config)

	self._text_config = table.set_defaults(self._text_config, {
		align = "right",
		keep_w = true,
		text = " "
	})
	self._seperator = self._text_config.seperator or TextLegendsBar.SEPERATOR
	self._lines = {}
end

-- Lines 1765-1767
function TextLegendsBar:_create_btn(data, text)
	return self:_create_legend(data, text)
end

-- Lines 1769-1778
function TextLegendsBar:_create_legend(data, text)
	data = data or {}

	local item = {
		item = text,
		enabled = data.enabled ~= false,
		force_break = data.force_break
	}

	if data.binding and data.func then
		item.listener = SpecialButtonBinding:new(data.binding, data.func, self)
	end

	return item
end

-- Lines 1780-1831
function TextLegendsBar:_update_items()
	for _, v in pairs(self._lines) do
		self:remove(v)
	end

	self._lines = {}

	local placer = self:placer()

	placer:clear()
	placer:set_start(self:w(), 0)
	self:set_size(self:w(), 0)

	-- Lines 1791-1798
	local function complete_line(text_item)
		self.make_fine_text(text_item, true)
		placer:add_left(text_item)
		placer:new_row()
		self:set_h(text_item:bottom())
		table.insert(self._lines, text_item)
	end

	local text_item

	for _, v in pairs(self._items) do
		if v.force_break then
			text_item = nil
		end

		if v.enabled then
			if text_item then
				local str = text_item:text()

				text_item:set_text(v.item .. self._seperator .. str)

				local _, _, w, _ = text_item:text_rect()

				if self._wrap and w > self:w() then
					text_item:set_text(str)
					complete_line(text_item)

					text_item = nil
				end
			end

			if not text_item then
				text_item = self:text(self._text_config)

				text_item:set_text(v.item)
			end
		end

		if v.listener then
			v.listener:set_enabled(v.enabled)
		end
	end

	if text_item then
		complete_line(text_item)
	end
end

TabItem = TabItem or class()

-- Lines 1838-1853
function TabItem:init(parent, panel_data, tab_data)
	self._on_pressed_callback = tab_data.callback
	self._active_state = tab_data.initial_state or false
	self._tab_panel = parent:panel(panel_data)
	self._tab_text = self._tab_panel:text({
		align = "center",
		halign = "grow",
		layer = 5,
		valign = "grow",
		vertical = "center",
		text = managers.localization:to_upper_text(tab_data.name_id),
		color = Color.black,
		font = medium_font,
		font_size = medium_font_size
	})

	local _, _, tw, th = self._tab_text:text_rect()

	self._tab_panel:set_size(tw + 10, th + 10)

	self._tab_rect = self._tab_panel:bitmap({
		layer = 3,
		texture = "guis/textures/pd2/shared_tab_box",
		visible = true,
		color = tweak_data.screen_colors.text,
		w = self._tab_panel:w(),
		h = self._tab_panel:h()
	})

	self:selected_changed(false)
end

-- Lines 1855-1859
function TabItem:selected_changed(state)
	self._active_state = state

	self._tab_rect:set_visible(state)
	self._tab_text:set_color(state and Color.black or tweak_data.screen_colors.button_stage_3)
end

-- Lines 1861-1863
function TabItem:inside(x, y)
	return self._tab_panel:inside(x, y)
end

-- Lines 1865-1878
function TabItem:hovered(state)
	if self._active_state then
		return
	end

	self._tab_text:set_color(state and tweak_data.screen_colors.button_stage_2 or tweak_data.screen_colors.button_stage_3)

	if self._hover_state ~= state then
		self._hover_state = state

		if state then
			managers.menu_component:post_event("highlight")
		end
	end
end

-- Lines 1880-1882
function TabItem:get_active_state()
	return self._active_state
end

-- Lines 1884-1888
function TabItem:pressed()
	if not self._active_state and self._on_pressed_callback then
		self._on_pressed_callback()
	end
end

-- Lines 1890-1892
function TabItem:bounds()
	return {
		left = self._tab_panel:left(),
		right = self._tab_panel:right(),
		top = self._tab_panel:top(),
		bottom = self._tab_panel:bottom()
	}
end

-- Lines 1894-1896
function TabItem:alive()
	return alive(self._tab_panel)
end
