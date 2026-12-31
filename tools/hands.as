_global.gfxExtensions = true;
var GOLD = 15980918;
var WHITE = 16777215;
var DARK = 1315342;
var STAGE_ASPECT = 16 / 9;
var ELLIPSE = 0;
var RECTANGLE = 1;
var GRADIENT = 2;
var MOVE = 1;
var RIGHT = 2;
var BOTTOM = 3;
var LEFT = 4;
var TOP = 5;
var CORNER = 6;
var FEATHER = 10;
var TURN = 11;
var PICK = 12;
var FAR = 3000;
var STEP = 1.5;
var BEAD_ANGLE = 67.5;
var BEAD_ASIDE = 110;
var g_picture = _root.createEmptyMovieClip("picture", 1);
var g_windows = [];
function roundness(kind, angle)
{
   if(kind != RECTANGLE)
   {
      return 1;
   }
   return Math.pow(Math.pow(Math.abs(Math.cos(angle)), 8) + Math.pow(Math.abs(Math.sin(angle)), 8), -0.125);
}
function pointAt(shape, degrees, scale)
{
   var angle = degrees * Math.PI / 180;
   var reach = roundness(shape.kind, angle) * scale;
   return {x:Math.cos(angle) * shape.width * reach, y:Math.sin(angle) * shape.height * reach};
}
function traceArc(clip, shape, scale, from, to)
{
   var p = pointAt(shape, from, scale);
   clip.moveTo(p.x, p.y);
   var count = Math.round((to - from) / STEP);
   var i = 1;
   while(i <= count)
   {
      p = pointAt(shape, from + i * STEP, scale);
      clip.lineTo(p.x, p.y);
      i++;
   }
}
function drawArc(clip, shape, scale, from, to, thickness, color, alpha)
{
   clip.lineStyle(thickness + 2.4, 0, alpha * 0.4);
   traceArc(clip, shape, scale, from, to);
   clip.lineStyle(thickness, color, alpha);
   traceArc(clip, shape, scale, from, to);
   clip.lineStyle();
}
function drawLine(clip, x, y, toX, toY, thickness, color, alpha)
{
   clip.lineStyle(thickness + 2.4, 0, alpha * 0.4);
   clip.moveTo(x, y);
   clip.lineTo(toX, toY);
   clip.lineStyle(thickness, color, alpha);
   clip.moveTo(x, y);
   clip.lineTo(toX, toY);
   clip.lineStyle();
}
function fillDisc(clip, x, y, radius, color, alpha)
{
   clip.beginFill(color, alpha);
   clip.moveTo(x + radius, y);
   var i = 1;
   while(i <= 24)
   {
      clip.lineTo(x + radius * Math.cos(i * Math.PI / 12), y + radius * Math.sin(i * Math.PI / 12));
      i++;
   }
   clip.endFill();
}
function fillBead(clip, x, y, radius, color, alpha)
{
   clip.beginFill(color, alpha);
   clip.moveTo(x + radius, y);
   clip.lineTo(x, y + radius);
   clip.lineTo(x - radius, y);
   clip.lineTo(x, y - radius);
   clip.lineTo(x + radius, y);
   clip.endFill();
}
function drawGrip(clip, x, y, isHot)
{
   fillDisc(clip, x, y, isHot ? 9.5 : 7.5, DARK, 80);
   fillDisc(clip, x, y, isHot ? 8 : 6, isHot ? GOLD : WHITE, 100);
}
function drawBead(clip, x, y, isHot)
{
   fillBead(clip, x, y, isHot ? 10.5 : 8.5, DARK, 80);
   fillBead(clip, x, y, isHot ? 8.5 : 6.5, isHot ? GOLD : WHITE, 100);
}
function drawTurn(clip, x, y, isHot)
{
   fillDisc(clip, x, y, isHot ? 10.5 : 8.5, DARK, 80);
   fillDisc(clip, x, y, isHot ? 9 : 7, isHot ? GOLD : WHITE, 100);
   fillDisc(clip, x, y, isHot ? 4.5 : 4, DARK, 100);
}
function drawCentre(clip, isHot)
{
   var color = isHot ? GOLD : WHITE;
   var arm = isHot ? 13 : 9;
   drawLine(clip, -arm, 0, arm, 0, isHot ? 3 : 2, color, 95);
   drawLine(clip, 0, -arm, 0, arm, isHot ? 3 : 2, color, 95);
}
function drawShape(clip, shape, part)
{
   var isMoved = part == MOVE;
   var soft = 1 + shape.feather;
   var i = 0;
   drawArc(clip, shape, soft, 0, 360, part == FEATHER ? 2.4 : 1.1, part == FEATHER ? GOLD : WHITE, part == FEATHER ? 100 : 75);
   drawArc(clip, shape, 1, 0, 360, isMoved ? 2.6 : 2, isMoved ? GOLD : WHITE, 95);
   if(part >= RIGHT && part <= TOP)
   {
      drawArc(clip, shape, 1, (part - RIGHT) * 90 - 45, (part - RIGHT) * 90 + 45, 3.4, GOLD, 100);
   }
   drawLine(clip, shape.stickX, shape.stickY, shape.turnX, shape.turnY, part == TURN ? 2.4 : 1.2, part == TURN ? GOLD : WHITE, 90);
   while(i < 4)
   {
      var p = pointAt(shape, i * 90, 1);
      drawGrip(clip, p.x, p.y, part == RIGHT + i);
      p = pointAt(shape, i * 90 + 45, 1);
      drawGrip(clip, p.x, p.y, part == CORNER + i);
      p = pointAt(shape, i % 2 == 0 ? i * 90 + BEAD_ANGLE : i * 90 + 90 - BEAD_ANGLE, soft);
      drawBead(clip, p.x, p.y, part == FEATHER);
      i++;
   }
}
function drawGradient(clip, shape, part)
{
   var isMoved = part == MOVE;
   var isSoft = part == FEATHER;
   var side = -1;
   while(side <= 1)
   {
      var y = side * shape.feather * 1080;
      drawLine(clip, -FAR, y, FAR, y, isSoft ? 2.4 : 1.1, isSoft ? GOLD : WHITE, isSoft ? 100 : 75);
      side += 2;
   }
   drawLine(clip, -FAR, 0, FAR, 0, isMoved ? 3 : 2, isMoved ? GOLD : WHITE, 95);
   drawLine(clip, 0, 0, shape.turnX, shape.turnY, part == TURN ? 2.4 : 1.2, part == TURN ? GOLD : WHITE, 90);
   side = -1;
   while(side <= 1)
   {
      drawBead(clip, -BEAD_ASIDE, side * shape.feather * 1080, isSoft);
      drawBead(clip, BEAD_ASIDE, side * shape.feather * 1080, isSoft);
      side += 2;
   }
}
function drawOther(clip, shape, part)
{
   var isHot = part == PICK;
   if(shape.kind == GRADIENT)
   {
      drawLine(clip, -FAR, 0, FAR, 0, isHot ? 2.6 : 1.4, isHot ? GOLD : WHITE, isHot ? 100 : 45);
   }
   else
   {
      drawArc(clip, shape, 1, 0, 360, isHot ? 2.6 : 1.4, isHot ? GOLD : WHITE, isHot ? 100 : 45);
   }
}
function fc_isReady()
{
   return 1;
}
function fc_setPicture(aspect)
{
   g_picture._xscale = 100 * STAGE_ASPECT / aspect;
}
function fc_clearWindow(slot)
{
   g_windows[slot]._visible = false;
}
function fc_setWindow(slot, isChosen, kind, x, y, width, height, turn, feather, part, turnX, turnY)
{
   var clip = g_windows[slot];
   if(clip == undefined)
   {
      clip = g_picture.createEmptyMovieClip("window" + slot, 10 + slot);
      g_windows[slot] = clip;
   }
   if(isChosen)
   {
      clip.swapDepths(50);
   }
   clip._visible = true;
   clip._x = x;
   clip._y = y;
   clip._rotation = turn;
   var drawn = [isChosen, kind, width, height, feather, part, turnX, turnY].join(" ");
   if(clip.drawn == drawn)
   {
      return undefined;
   }
   clip.drawn = drawn;
   clip.clear();
   var shape = {kind:kind, width:width, height:height, feather:feather, turnX:turnX, turnY:turnY, stickX:0, stickY:0};
   if(!isChosen)
   {
      drawOther(clip, shape, part);
      return undefined;
   }
   if(kind == GRADIENT)
   {
      drawGradient(clip, shape, part);
   }
   else
   {
      var away = Math.sqrt(turnX * turnX + turnY * turnY);
      var isAcross = Math.abs(turnX) > Math.abs(turnY);
      var edge = isAcross ? width : height;
      if(away > edge)
      {
         shape.stickX = isAcross ? (turnX > 0 ? edge : -edge) : 0;
         shape.stickY = isAcross ? 0 : turnY > 0 ? edge : -edge;
      }
      drawShape(clip, shape, part);
   }
   drawCentre(clip, part == MOVE);
   drawTurn(clip, turnX, turnY, part == TURN);
}
_root.tabEnabled = false;
_root._focusrect = false;
fc_setPicture(STAGE_ASPECT);
