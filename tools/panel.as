_global.gfxExtensions = true;
var GOLD = 15980918;
var TEXT = 15854038;
var QUIET = 14538178;
var DARK = 2234892;
var RED = 12596253;
var PAPER = 14274747;
var WHITE = 16777215;
var STAGE_WIDTH = 1920;
var STAGE_HEIGHT = 1080;
var PANEL_WIDTH = 900;
var PANEL_MARGIN = 84;
var PANEL_TOP = 62;
var PANEL_SIZE = 0.7;
var GROUND_ALPHA = 42;
var GROUND_EDGE = 26;
var TEXT_LEFT = 60;
var TEXT_RIGHT = 876;
var TAB_TOP = 80;
var TAB_LINE = 126;
var TAB_GAP = 34;
var ROWS_TOP = 146;
var ROW_HEIGHT = 54;
var TRACK_LEFT = 504;
var TRACK_WIDTH = 255;
var KEYS_GAP = 30;
var KEYS_LINE = 42;
var KEYS_SMALLEST = 0.8;
var ICON_HEIGHT = 40;
var ICON_TOP = -4;
var DOUBLE_CLICK = 600;
var PART_GAP = 30;
var FADED = 6047278;
var SLIDER = 0;
var CHOICE = 1;
var SWITCH = 2;
var PICKER = 3;
var TEXT_DROP = 10;
var g_panel = _root.createEmptyMovieClip("panel", 10);
var g_tabs = [];
var g_rows = [];
var g_keys = [];
var g_next = 100;
var g_tab = -1;
var g_row = -1;
var g_drag = -1;
var g_mouseX = -1;
var g_mouseY = -1;
var g_isDown = false;
var g_upAt = -1;
var g_keyLines = 1;
function fillBox(clip, x, y, width, height, color, alpha)
{
   clip.beginFill(color, alpha);
   clip.moveTo(x, y);
   clip.lineTo(x + width, y);
   clip.lineTo(x + width, y + height);
   clip.lineTo(x, y + height);
   clip.lineTo(x, y);
   clip.endFill();
}
function fillArrow(clip, x, y, reach, color)
{
   clip.beginFill(color, 100);
   clip.moveTo(x, y - 7);
   clip.lineTo(x + reach, y);
   clip.lineTo(x, y + 7);
   clip.lineTo(x, y - 7);
   clip.endFill();
}
function shadeText(clip, isBright)
{
   clip.tf.filters = isBright ? [new flash.filters.DropShadowFilter(1, 45, 0, 0.9, 4, 4, 2)] : [];
}
function addText(parent, symbol, name, x, y, uiText, color)
{
   var clip = parent.attachMovie(symbol, name, parent.getNextHighestDepth());
   clip._x = x;
   clip._y = y;
   clip.tf.text = uiText;
   clip.tf.textColor = color;
   shadeText(clip, color > 8388608);
   return clip;
}
function narrowText(clip, width)
{
   clip._xscale = 100;
   clip._xscale = Math.min(100, 100 * width / Math.max(1, clip.tf.textWidth + 4));
}
function removeAll(list)
{
   while(list.length > 0)
   {
      list.pop().removeMovieClip();
   }
}
function sendEvent(what, index, value)
{
   flash.external.ExternalInterface.call("onPanel", what, index, value);
}
function groundBottom()
{
   return ROWS_TOP + g_rows.length * ROW_HEIGHT + 65 + (g_keyLines - 1) * KEYS_LINE + GROUND_EDGE;
}
function sendPointer(what)
{
   var x = g_panel._xmouse;
   var y = g_panel._ymouse;
   var isOver = x >= 0 && x <= PANEL_WIDTH + GROUND_EDGE && y >= -GROUND_EDGE && y <= groundBottom();
   flash.external.ExternalInterface.call("onPointer", what, _root._xmouse, _root._ymouse, isOver);
}
function cry_onResize(width, height, screenWidth, screenHeight)
{
   var wide = screenWidth / screenHeight / (STAGE_WIDTH / STAGE_HEIGHT);
   var scaleW = wide > 1 ? 1 / wide : 1;
   var scaleH = wide > 1 ? 1 : wide;
   scaleW *= PANEL_SIZE;
   scaleH *= PANEL_SIZE;
   g_panel._xscale = scaleW * 100;
   g_panel._yscale = scaleH * 100;
   g_panel._x = STAGE_WIDTH - (PANEL_WIDTH + PANEL_MARGIN) * scaleW;
   g_panel._y = PANEL_TOP * scaleH;
}
function placeTabs()
{
   var width = 0;
   var i = 0;
   while(i < g_tabs.length)
   {
      width += g_tabs[i].size;
      i++;
   }
   var room = PANEL_WIDTH - TEXT_LEFT;
   var gap = g_tabs.length > 1 ? Math.min(TAB_GAP, Math.max(14, (room - width) / (g_tabs.length - 1))) : 0;
   var scale = Math.min(1, (room - gap * (g_tabs.length - 1)) / width);
   var x = TEXT_LEFT;
   i = 0;
   while(i < g_tabs.length)
   {
      g_tabs[i]._x = x;
      g_tabs[i]._xscale = scale * 100;
      x += g_tabs[i].size * scale + gap;
      i++;
   }
}
function drawTab(tab, isChosen)
{
   tab.usual._visible = !isChosen;
   tab.strong._visible = isChosen;
   tab.line.clear();
   if(isChosen)
   {
      fillBox(tab.line, 0, TAB_LINE - TAB_TOP - 2, tab.size, 4, GOLD, 100);
   }
}
function drawSlider(row, isChosen)
{
   var track = row.track;
   track.clear();
   fillBox(track, -1, 25, TRACK_WIDTH + 2, 5, isChosen ? DARK : WHITE, isChosen ? 45 : 20);
   fillBox(track, 0, 26, TRACK_WIDTH, 3, 0, isChosen ? 10 : 65);
   fillBox(track, TRACK_WIDTH * row.from, 26, TRACK_WIDTH * (row.share - row.from), 3, RED, 100);
   if(row.mark >= 0)
   {
      fillBox(track, TRACK_WIDTH * row.mark - 1, 19, 2, 17, isChosen ? DARK : WHITE, isChosen ? 70 : 60);
   }
   fillBox(track, TRACK_WIDTH * row.share - 4, 16, 9, 23, isChosen ? DARK : 8016656, 100);
   fillBox(track, TRACK_WIDTH * row.share - 3, 17, 7, 21, isChosen ? DARK : 15779418, 100);
}
function drawSwitch(row, isChosen)
{
   var isOn = row.share > 0;
   var color = isChosen ? DARK : isOn ? GOLD : PAPER;
   var box = row.track;
   var left = TEXT_RIGHT - TRACK_LEFT - 58;
   box.clear();
   fillBox(box, left, 14, 58, 27, color, isChosen || isOn ? 100 : 60);
   fillBox(box, left + 2, 16, 54, 23, isChosen ? 14402150 : 1315342, 100);
   fillBox(box, left + (isOn ? 31 : 5), 19, 22, 17, isOn ? color : isChosen ? 9074252 : 9274739, 100);
}
function drawChoice(row, isChosen)
{
   row.track.clear();
   if(isChosen)
   {
      fillArrow(row.track, row.back - TRACK_LEFT, 27, -9, DARK);
      fillArrow(row.track, TEXT_RIGHT - TRACK_LEFT + 7, 27, 9, DARK);
   }
}
function placeParts(row)
{
   var x = TEXT_RIGHT;
   var i = row.parts.length - 1;
   while(i >= 0)
   {
      x -= row.parts[i].size;
      row.parts[i]._x = x;
      row.back = x - 10;
      x -= PART_GAP;
      i--;
   }
}
function drawParts(row, isChosen)
{
   var i = 0;
   while(i < row.parts.length)
   {
      var part = row.parts[i];
      var isPicked = i == row.part;
      part.usual._visible = !isPicked;
      part.strong._visible = isPicked;
      part.usual.tf.textColor = isChosen ? FADED : QUIET;
      part.strong.tf.textColor = isChosen ? DARK : GOLD;
      shadeText(part.usual, !isChosen);
      shadeText(part.strong, !isChosen);
      part.line.clear();
      if(isPicked)
      {
         fillBox(part.line, 0, 43, part.size, 3, isChosen ? DARK : GOLD, 100);
      }
      i++;
   }
}
function drawRow(row)
{
   var isChosen = g_rows[g_row] == row;
   row.ribbon._visible = isChosen;
   row.label._visible = !isChosen;
   row.labelStrong._visible = isChosen;
   row.amount._visible = !isChosen && row.kind < SWITCH;
   row.amountStrong._visible = isChosen && row.kind < SWITCH;
   if(row.kind == SLIDER)
   {
      drawSlider(row, isChosen);
   }
   else if(row.kind == SWITCH)
   {
      drawSwitch(row, isChosen);
   }
   else
   {
      drawChoice(row, isChosen);
      drawParts(row, isChosen);
   }
}
function rowUnderMouse()
{
   var x = g_panel._xmouse;
   var index = Math.floor((g_panel._ymouse - ROWS_TOP) / ROW_HEIGHT);
   return x >= 0 && x <= PANEL_WIDTH && index >= 0 && index < g_rows.length ? index : -1;
}
function shareUnderMouse()
{
   return Math.max(0, Math.min(1, (g_panel._xmouse - TRACK_LEFT) / TRACK_WIDTH));
}
function pressRow(index)
{
   var row = g_rows[index];
   var x = g_panel._xmouse;
   if(index != g_row)
   {
      sendEvent("row", index, 0);
   }
   if(row.kind == SLIDER)
   {
      if(x > TRACK_LEFT - 14 && x < TRACK_LEFT + TRACK_WIDTH + 14)
      {
         g_drag = index;
         sendEvent("place", index, shareUnderMouse());
      }
   }
   else if(row.kind == SWITCH)
   {
      sendEvent("step", index, 1);
   }
   else if(row.kind == PICKER)
   {
      var i = 0;
      while(i < row.parts.length)
      {
         if(x > row.parts[i]._x - PART_GAP / 2 && x < row.parts[i]._x + row.parts[i].size + PART_GAP / 2)
         {
            sendEvent("part", index, i);
         }
         i++;
      }
   }
   else if(x > row.back - 24)
   {
      sendEvent("step", index, x < row.back + 20 ? -1 : 1);
   }
}
function pressTab()
{
   var x = g_panel._xmouse;
   var i = 0;
   while(i < g_tabs.length)
   {
      if(x > g_tabs[i]._x - 8 && x < g_tabs[i]._x + g_tabs[i]._xscale / 100 * g_tabs[i].size + 8)
      {
         sendEvent("tab", i, 0);
         return undefined;
      }
      i++;
   }
}
function followMouse()
{
   var x = Math.round(g_panel._xmouse);
   var y = Math.round(g_panel._ymouse);
   if(x == g_mouseX && y == g_mouseY)
   {
      return undefined;
   }
   var isFirst = g_mouseX == -1 && g_mouseY == -1;
   g_mouseX = x;
   g_mouseY = y;
   sendPointer("move");
   if(isFirst)
   {
      return undefined;
   }
   if(g_drag >= 0)
   {
      sendEvent("place", g_drag, shareUnderMouse());
      return undefined;
   }
   var index = rowUnderMouse();
   if(index >= 0 && index != g_row)
   {
      sendEvent("row", index, 0);
   }
}
var g_mouse = new Object();
g_mouse.onMouseMove = followMouse;
g_panel.onEnterFrame = followMouse;
function press()
{
   g_isDown = true;
   sendPointer("down");
   var y = g_panel._ymouse;
   var index = rowUnderMouse();
   if(index >= 0)
   {
      pressRow(index);
   }
   else if(y > TAB_TOP - 8 && y < TAB_LINE + 8)
   {
      pressTab();
   }
}
g_mouse.onMouseDown = function(button)
{
   if(button > 1)
   {
      return undefined;
   }
   press();
};
g_mouse.onMouseUp = function(button)
{
   followMouse();
   if(button > 1)
   {
      g_drag = -1;
      return undefined;
   }
   if(!g_isDown && g_upAt >= 0 && getTimer() - g_upAt < DOUBLE_CLICK)
   {
      press();
      return undefined;
   }
   g_drag = -1;
   g_isDown = false;
   g_upAt = getTimer();
   sendPointer("up");
};
g_mouse.onMouseWheel = function(delta)
{
   sendEvent("wheel", g_row, delta > 0 ? 1 : -1);
};
function fc_start(uiTitle)
{
   removeAll(g_tabs);
   fc_clearKeys();
   fc_clearRows();
   g_tab = -1;
   g_mouseX = -1;
   g_mouseY = -1;
   g_isDown = false;
   g_upAt = -1;
   g_panel.title.tf.text = uiTitle;
}
function fc_isReady()
{
   return 1;
}
function fc_addTab(uiText)
{
   var tab = g_panel.createEmptyMovieClip("tab" + g_next, g_next++);
   tab._y = TAB_TOP;
   tab.usual = addText(tab, "TextLeft", "usual", -2, 0, uiText, QUIET);
   tab.strong = addText(tab, "StrongLeft", "strong", -2, 0, uiText, GOLD);
   tab.size = Math.max(20, tab.usual.tf.textWidth);
   narrowText(tab.strong, tab.size + 4);
   tab.createEmptyMovieClip("line", 50);
   g_tabs.push(tab);
   drawTab(tab, false);
   placeTabs();
}
function fc_chooseTab(index)
{
   drawTab(g_tabs[g_tab], false);
   g_tab = index;
   drawTab(g_tabs[g_tab], true);
}
function fc_clearKeys()
{
   removeAll(g_keys);
}
function fc_addKey(uiKey, uiText)
{
   var last = g_keys[g_keys.length - 1];
   var key = g_panel.createEmptyMovieClip("key" + g_next, g_next++);
   var cap = addText(key, "KeyCap", "cap", 0, 3, uiKey, 1840651);
   var width = cap.tf.textWidth + 22;
   cap._x = width / 2 - 60;
   fillBox(key, 0, 0, width, 31, PAPER, 100);
   finishKey(key, width, uiText);
}
function finishKey(key, width, uiText)
{
   var what = addText(key, "KeyText", "what", width + 8, 0, uiText, QUIET);
   key.size = width + 14 + what.tf.textWidth;
   g_keys.push(key);
   placeKeys();
}
function fc_addButtons(uiIcons, uiText)
{
   var key = g_panel.createEmptyMovieClip("key" + g_next, g_next++);
   var names = uiIcons.split(" ");
   var width = 0;
   var i = 0;
   while(i < names.length)
   {
      var icon = key.attachMovie(names[i], "icon" + i, key.getNextHighestDepth());
      icon._x = width;
      icon._y = ICON_TOP;
      icon._xscale = ICON_HEIGHT / 64 * 100;
      icon._yscale = icon._xscale;
      width += icon._width + 2;
      i++;
   }
   finishKey(key, width - 4, uiText);
}
function keysWidth(from, to)
{
   var width = -KEYS_GAP;
   var i = from;
   while(i < to)
   {
      width += g_keys[i].size + KEYS_GAP;
      i++;
   }
   return width;
}
function placeKeys()
{
   var room = PANEL_WIDTH - TEXT_LEFT;
   var count = g_keys.length;
   var second = count;
   var widest = keysWidth(0, count);
   if(room < widest * KEYS_SMALLEST)
   {
      var i = 1;
      while(i < count)
      {
         var width = Math.max(keysWidth(0, i), keysWidth(i, count));
         if(width < widest)
         {
            widest = width;
            second = i;
         }
         i++;
      }
   }
   g_keyLines = second < count ? 2 : 1;
   var scale = Math.min(1, room / widest);
   var top = ROWS_TOP + g_rows.length * ROW_HEIGHT + 34;
   var x = TEXT_LEFT;
   i = 0;
   while(i < count)
   {
      if(i == second)
      {
         x = TEXT_LEFT;
      }
      g_keys[i]._x = x;
      g_keys[i]._y = top + (i < second ? 0 : KEYS_LINE);
      g_keys[i]._xscale = scale * 100;
      g_keys[i]._yscale = scale * 100;
      x += (g_keys[i].size + KEYS_GAP) * scale;
      i++;
   }
   g_panel.ground.clear();
   fillBox(g_panel.ground, 0, -GROUND_EDGE, PANEL_WIDTH + GROUND_EDGE, groundBottom() + GROUND_EDGE, 0, GROUND_ALPHA);
}
function fc_clearRows()
{
   removeAll(g_rows);
   g_row = -1;
   g_drag = -1;
}
function fc_addRow(kind, uiText)
{
   var row = g_panel.createEmptyMovieClip("row" + g_next, g_next++);
   row._y = ROWS_TOP + g_rows.length * ROW_HEIGHT;
   row.kind = kind;
   row.share = 0;
   row.mark = -1;
   row.from = 0;
   row.part = 0;
   row.parts = [];
   row.back = TEXT_RIGHT;
   row.ribbon = row.attachMovie("Ribbon", "ribbon", 1);
   row.ribbon._y = -2;
   var width = kind == SLIDER ? TRACK_LEFT - TEXT_LEFT - 24 : 430;
   row.label = addText(row, "TextLeft", "label", TEXT_LEFT - 2, TEXT_DROP, uiText, kind == PICKER ? GOLD : TEXT);
   row.labelStrong = addText(row, "StrongLeft", "labelStrong", TEXT_LEFT - 2, TEXT_DROP, uiText, DARK);
   narrowText(row.label, width);
   narrowText(row.labelStrong, width);
   row.amount = addText(row, "TextRight", "amount", TEXT_RIGHT - 418, TEXT_DROP, "", kind == PICKER ? GOLD : TEXT);
   row.amountStrong = addText(row, "StrongRight", "amountStrong", TEXT_RIGHT - 418, TEXT_DROP, "", DARK);
   row.createEmptyMovieClip("track", 60);
   row.track._x = TRACK_LEFT;
   if(kind == PICKER)
   {
      fillBox(row, TEXT_LEFT, 0, PANEL_WIDTH - TEXT_LEFT, 1, GOLD, 35);
   }
   g_rows.push(row);
   drawRow(row);
   placeKeys();
}
function fc_addPart(uiText)
{
   var row = g_rows[g_rows.length - 1];
   var part = row.createEmptyMovieClip("part" + row.parts.length, 70 + row.parts.length);
   part.usual = addText(part, "TextLeft", "usual", -2, TEXT_DROP, uiText, QUIET);
   part.strong = addText(part, "StrongLeft", "strong", -2, TEXT_DROP, uiText, GOLD);
   part.size = Math.max(20, part.usual.tf.textWidth);
   narrowText(part.strong, part.size + 4);
   part.createEmptyMovieClip("line", 50);
   row.parts.push(part);
   placeParts(row);
   drawRow(row);
}
function fc_setRow(index, uiText, share, mark, from)
{
   var row = g_rows[index];
   row.amount.tf.text = uiText;
   row.amountStrong.tf.text = uiText;
   if(row.kind == PICKER)
   {
      row.part = share;
   }
   else
   {
      row.back = TEXT_RIGHT - row.amountStrong.tf.textWidth - 10;
   }
   row.share = share;
   row.mark = mark;
   row.from = from;
   drawRow(row);
}
function fc_chooseRow(index)
{
   var before = g_rows[g_row];
   g_row = index;
   drawRow(before);
   drawRow(g_rows[g_row]);
}
_root.shade._visible = false;
g_panel.createEmptyMovieClip("ground", 0);
g_panel.createEmptyMovieClip("rule", 1);
fillBox(g_panel.rule, TEXT_LEFT, TAB_LINE, PANEL_WIDTH - TEXT_LEFT, 1, GOLD, 35);
g_panel.attachMovie("Title", "title", 2);
g_panel.title._x = TEXT_LEFT - 2;
g_panel.title.tf.textColor = GOLD;
Mouse.addListener(g_mouse);
_root.tabEnabled = false;
_root._focusrect = false;
cry_onResize(STAGE_WIDTH, STAGE_HEIGHT, STAGE_WIDTH, STAGE_HEIGHT);
