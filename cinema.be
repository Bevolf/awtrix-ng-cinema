# @hub X9xao0y3uFBv d95f87b717e0fab6fa7e5dfd69d86c169bfdbcbc88622b12714d1cc84e7ad297
# @name    Cinema
# @desc    11 iconic movie scenes in pixel art, a different one each time; switch each movie on or off
# @author  Benjen Zareth
# @version 1.1
# @display 52x16
# @config  movie        select "Movie to play" default=random options=random,delorean,et,trench,jurassic,lightsabers,jaws,ghostbusters,indiana,terminator,tron,titanic help="random: a different movie each time, among those switched on below"
# @config  delorean     bool "Back to the Future"          default=true group="Movies"
# @config  et           bool "E.T., the bike and the moon" default=true group="Movies"
# @config  trench       bool "Star Wars, the trench run"   default=true group="Movies"
# @config  jurassic     bool "Jurassic Park, the T-Rex"    default=true group="Movies"
# @config  lightsabers  bool "Star Wars, the duel"         default=true group="Movies"
# @config  jaws         bool "Jaws"                        default=true group="Movies"
# @config  ghostbusters bool "Ghostbusters"                default=true group="Movies"
# @config  indiana      bool "Indiana Jones"               default=true group="Movies"
# @config  terminator   bool "Terminator"                  default=true group="Movies"
# @config  tron         bool "Tron"                        default=true group="Movies"
# @config  titanic      bool "Titanic"                     default=true group="Movies"
# @config  next_page    bool "Next page when the movie ends" default=true

import math

# Each movie is a class: init(c) prepares it, image(t, dt) draws the moment t (ms)
# and returns true once it is over. "c" is the Cinema class, which provides the shared tools.

class DeLorean
  var c, auto, ville, defile, flammes, souffle

  def init(c)
    self.c = c
    self.auto = c.dessin([
      "....LLLLLLL.......",
      "..vLkkkSkkkL......",
      "vBLkkkkSkkkkLL....",
      "vvSSSSSSSSSSSSSSS.",
      "rSSSSSDSSSSSSSSSSj",
      "DDDDDDDDDDDDDDDDDD",
      ".DKWWKDDDDDDKWWKD.",
      "..KWWK......KWWK.."])
    self.ville = []
    while size(self.ville) < 96
      var h = 2 + math.rand() % 4
      for k : 0 .. 3 + math.rand() % 4 self.ville.push(h) end
      self.ville.push(0)
    end
    self.flammes = []
    for k : 0 .. 103 self.flammes.push(math.rand() % 4) end
    self.defile = 0.0
    self.souffle = 0
  end

  # A tire track: embers on the ground and flames above, strength from 0 to 100.
  def trace(base, rang, debut, fin, force)
    for x : debut .. fin
      var h = self.flammes[rang * 52 + x] * force / 100
      pixel(x, base, force > 60 ? (h > 0 ? 0xFFF0A0 : 0xFFC020) : force > 25 ? 0xFFA818 : rgb(60 + force * 5, force, 0))
      if h > 0 pixel(x, base - 1, h > 1 ? 0xFFC010 : 0xF07008) end
      if h > 1 pixel(x, base - 2, h > 2 ? 0xFF8008 : 0xB03004) end
      if h > 2 && rang == 0 pixel(x, base - 3, 0x982404) end
    end
  end

  def image(t, dt)
    var lance = 5800
    var saut = 6180
    var p = clamp(t / 48, 0, 100)
    var vitesse = 88 * (200 * p - p * p) / 10000
    if t < lance self.defile += vitesse * dt / 1400.0 end
    clear(0x02020C)
    self.c.etoiles(t, 12, 7)
    var d = int(self.defile)
    for x : 0 .. 51
      var i = (x + d / 2) % 96
      for y : 11 - self.ville[i] .. 10
        pixel(x, y, (i * 7 + y * 5) % 11 == 0 ? 0x705818 : 0x0C1022)
      end
      pixel(x, 11, 0x2C2C34)
      pixel(x, 15, (x + d) % 10 < 4 && t < lance ? 0x8C8C70 : 0x141418)
    end
    rect_fill(0, 12, 52, 3, 0x141418)

    if t < saut
      var px = t < 700 ? -18 + 24 * t / 700 : 6
      if t > lance px = 6 + 20 * (t - lance) / 380 end
      self.c.poser(self.auto, px, 7 - (vitesse > 20 && (t / 90) % 5 == 0 ? 1 : 0), false)
      for k : 0 .. 3 pixel(px + 18 + k, 12, [0x706838, 0x504A28, 0x302C18, 0x181610][k]) end
      if t > 4800
        for k : 0 .. 9 pixel(px + math.rand() % 18, 7 + math.rand() % 8, 0x90D0FF) end
        for n : 0 .. 2
          var x = px + math.rand() % 18
          var y = 5 + math.rand() % 4
          for s : 0 .. 3
            var nx = x + math.rand() % 7 - 2
            var ny = y + math.rand() % 5 - 2
            line(x, y, nx, ny, s % 2 == 0 ? 0xC0E8FF : 0x3890FF)
            x = nx
            y = ny
          end
        end
      end
      font("matrix-chunky6")
      var v = str(vitesse)
      text(33 - text_width(v), 6, v, vitesse >= 88 && (t / 100) % 2 == 0 ? 0xFFB0A0 : 0xFF2810)
      text(35, 6, "MPH", 0x902010)
      return false
    end

    var passe = t - saut
    if t - self.souffle > 70
      self.souffle = t
      for k : 0 .. 103 self.flammes[k] = clamp(self.flammes[k] + math.rand() % 5 - 2, 0, 3) end
    end
    var force = clamp(200 - passe / 25, 0, 100)
    var e = clamp((passe - 100) / 22, 0, 14)
    self.trace(11, 0, 35 - e, 35 + e, force)
    self.trace(15, 1, 35 - e, 35 + e, force)
    if passe < 160
      clear(passe < 70 ? 0xFFFFFF : 0x80B8FF)
    elif passe < 420
      circle(35, 9, passe / 14, 0xA0D8FF)
      circle(35, 9, passe / 28, 0x3070FF)
    else
      self.c.circuits(6)
    end
    return passe > 5300
  end
end

class Velo
  var c, velo, sapins

  def init(c)
    self.c = c
    self.velo = c.dessin([
      "......kk.....",
      "......kk.....",
      ".....kkk..ww.",
      ".....kkkkkww.",
      ".....kk..kkkk",
      ".kk..kkk..kk.",
      "k..kkk.k.k..k",
      "k..k.....k..k",
      ".kk.......kk."])
    self.sapins = []
    while size(self.sapins) < 90
      var h = 2 + math.rand() % 4
      for k : 1 .. h self.sapins.push(k) end
      for k : 1 .. h - 1 self.sapins.push(h - k) end
    end
  end

  def image(t, dt)
    clear(0x0A1440)
    self.c.etoiles(t, 14, 12)
    self.c.disque(26, 7, 8, 0x1C2C60)
    self.c.disque(26, 7, 7, 0xF8ECC0)
    rect_fill(22, 4, 3, 2, 0xDCCB98)
    rect_fill(28, 3, 2, 3, 0xDCCB98)
    rect_fill(24, 9, 4, 2, 0xDCCB98)
    pixel(30, 9, 0xDCCB98)
    pixel(21, 8, 0xDCCB98)
    var x = t / 150 - 14
    var y = int(8.5 - 6.5 * math.sin(clamp(t / 9900.0, 0, 1) * math.pi))
    self.c.poser(self.velo, x, y, false)
    # E.T.'s heart glows in the basket.
    if (t / 450) % 2 == 0
      pixel(x + 10, y + 3, 0xFF3010)
    end
    for k : 0 .. 51
      var h = self.sapins[(k + t / 260) % size(self.sapins)]
      line(k, 16 - h, k, 15, 0x01040A)
    end
    return t > 10200
  end
end

class Tranchee
  var c, prof, tons, tirs, dernier, bouts, vaisseau

  # Each pixel gets its depth in the trench once and for all; scrolling then only
  # shifts the texture.
  def init(c)
    self.c = c
    self.prof = []
    for y : 0 .. 15
      for x : 0 .. 51
        var dx = x - 25.5
        if dx < 0 dx = -dx end
        var dy = y - 5.5
        var mur = 15.0 / dx
        if dy < 0 && -dy * mur / 15.0 > 0.6
          self.prof.push(-1)
        else
          var d = mur
          var motif = dy * mur > 3 ? 1 : dy * mur < -3 ? 2 : 0
          if dy > 0 && 8.5 / dy < mur
            d = 8.5 / dy
            motif = dx * d > 7 ? 3 : 4
          end
          if d > 24 d = 24.0 end
          var l = clamp(int(d * 1.1), 0, 7)
          self.prof.push(l * 1000000 + motif * 100000 + int(d * 10))
        end
      end
    end
    self.tons = []
    for l : 0 .. 7
      for k : 0 .. 3
        var p = [100, 80, 62, 48, 36, 26, 18, 10][l]
        self.tons.push(c.teinte([0x98A0B0, 0x70788C, 0x848CA0, 0x3C4454][k], p))
      end
    end
    self.tirs = []
    self.dernier = 0
    self.bouts = []
    for k : 0 .. 45
      var a = math.rand() % 628 / 100.0
      var v = 6.0 + math.rand() % 34
      self.bouts.push([math.cos(a) * v, math.sin(a) * v * 0.6, [0xFFFFFF, 0xFFD060, 0xFF8020, 0xB0B8C8][k % 4]])
    end
    self.vaisseau = c.dessin([
      "S.......S",
      ".SK...KS.",
      "..rLSLr..",
      "...SkS...",
      "..rLSLr..",
      ".SK...KS.",
      "S.......S"])
  end

  def image(t, dt)
    if t < 7900
      clear(0x010108)
      self.c.etoiles(0, 16, 6)
      var i = 0
      var s = t / 22
      for y : 0 .. 15
        for x : 0 .. 51
          var v = self.prof[i]
          if v >= 0
            var l = v / 1000000
            var m = v / 100000 % 10
            var d = v % 100000 + s
            var k = d % 24 < 4 ? 3 : (d / 24 * 7 + m * 5) % 3
            pixel(x, y, self.tons[l * 4 + k])
          end
          i += 1
        end
      end
      if t - self.dernier > 300 && t < 7000
        self.dernier = t
        self.tirs.push([math.rand() % 52, 4 + math.rand() % 14, t])
      end
      var n = size(self.tirs) - 1
      while n >= 0
        var r = self.tirs[n]
        var p = (t - r[2]) / 420.0
        if p > 1
          self.tirs.remove(n)
        else
          var a = p * p
          var b = a + 0.16
          line(int(26 + (r[0] - 26) * a), int(5 + (r[1] - 5) * a), int(26 + (r[0] - 26) * b), int(5 + (r[1] - 5) * b), 0x50FF50)
        end
        n -= 1
      end
      var vx = 21.5 + 9 * math.sin(t / 620.0)
      if t > 6000 vx = 21.5 + (vx - 21.5) * clamp(7000 - t, 0, 1000) / 1000 end
      self.c.poser(self.vaisseau, int(vx), int(7.5 + 1.5 * math.sin(t / 410.0)), false)
      if t > 7000
        var q = (t - 7000) / 900.0
        var ty = int(9 - 4 * q)
        pixel(25, ty, 0xFF80E0)
        pixel(27, ty, 0xFF80E0)
        pixel(26, ty, 0xFFD0F8)
      end
      return false
    end
    clear(0x010108)
    self.c.etoiles(t, 20, 16)
    if t < 9300
      self.c.disque(26, 8, 7, 0x68707C)
      self.c.disque(24, 7, 5, 0x8890A0)
      line(19, 9, 33, 9, 0x30363E)
      circle_fill(23, 5, 1, 0x484E58)
      if t > 8700 && (t / 70) % 2 == 0 circle_fill(26, 8, 3, 0xFFE080) end
      return false
    end
    var passe = t - 9300
    if passe < 180
      clear(0xFFFFFF)
      return false
    end
    var r = passe / 24
    if r < 40
      line(26 - r, 8, 26 + r, 8, 0xFFB040)
      line(26 - r * 3 / 4, 7, 26 + r * 3 / 4, 7, 0x804010)
      line(26 - r * 3 / 4, 9, 26 + r * 3 / 4, 9, 0x804010)
      circle(26, 8, r / 2, 0x604020)
    end
    for b : self.bouts
      pixel(int(26 + b[0] * passe / 1000), int(8 + b[1] * passe / 1000), b[2])
    end
    if passe > 600 self.c.heure_grande(0xFFE060) end
    return passe > 4200
  end
end

class Jurassic
  var c, rex, gueule

  def init(c)
    self.c = c
    self.rex = c.dessin([
      "...kkkkkk.............",
      "..kkkkkkkkk...........",
      ".kkkkkkkkkkk..........",
      "kkkkkkkkkkkk..........",
      "kkkkkkkkkkkkk.........",
      "..kkkkkkkkkkkkk.......",
      "......kkkkkkkkkkk.....",
      ".......kkkkkkkkkkkk...",
      "......kk.kkkkkkkkkkkkk",
      "......k..kkkkkkkk..kkk",
      ".........kkkkkkkk.....",
      ".........kkk..kkk.....",
      "..........kk...kk.....",
      ".........kkk..kkk....."])
    self.gueule = c.dessin([
      "..kkkkkkkk............",
      ".kkkkkkkkkkk..........",
      "kkkkkkkkkkkk..........",
      "k.k.k.kkkkkk..........",
      "......kkkkkkk.........",
      ".k.k.kkkkkkkkkk.......",
      ".kkkkkkkkkkkkkkkk.....",
      "..kkkk.kkkkkkkkkkkk...",
      "......kk.kkkkkkkkkkkkk",
      "......k..kkkkkkkk..kkk",
      ".........kkkkkkkk.....",
      ".........kkk..kkk.....",
      "..........kk...kk.....",
      ".........kkk..kkk....."])
  end

  def image(t, dt)
    var pas = t % 1250
    var bas = pas < 70 || (pas > 110 && pas < 160) ? 1 : 0
    var cri = t > 8300 && t < 10200
    if cri bas = (t / 45) % 2 end
    var eclair = (t > 5400 && t < 5520) || (t > 5620 && t < 6250) || cri
    clear(eclair ? (cri && (t / 60) % 5 == 0 ? 0xE0E8FF : 0x8094C0) : 0x04060E)
    for x : 14 .. 51
      var h = 2 + (x * 7 + x / 3 * 5) % 4
      line(x, 16 - h, x, 15, eclair ? 0x18202C : 0x060A0A)
    end
    if eclair
      self.c.poser(cri ? self.gueule : self.rex, cri ? 22 : 26, 2 + bas, false)
      pixel(cri ? 27 : 31, (cri ? 3 : 4) + bas, 0xFFD020)
    elif t > 6250 && (t / 130) % 17 != 0
      pixel(31, 4 + bas, 0xB08010)
    end
    for k : 0 .. 2
      line(17, 4 + k * 4 + bas, 51, 4 + k * 4 + bas, eclair ? 0x303848 : 0x1C2430)
      line(18 + k * 16, 1 + bas, 18 + k * 16, 15, 0x484E5C)
    end
    for k : 0 .. 15
      var x = (k * 31 + t / 110) % 52
      var y = (k * 13 + t / 16 + k * k) % 20
      line(x, y - 2, x, y, eclair ? 0xB0C0E0 : 0x2C3C58)
    end
    # The glass of water: a ripple leaves the centre at each footstep.
    rect_fill(0, 3, 14, 13, 0x0C0806)
    rect_fill(0, 14, 14, 2, 0x5A3418)
    rect_fill(3, 8 + bas, 8, 6 - bas, 0x1C50A8)
    line(2, 4 + bas, 2, 13, 0x7890A8)
    line(11, 4 + bas, 11, 13, 0x7890A8)
    line(3, 13, 10, 13, 0x7890A8)
    var onde = pas / 90
    for x : 3 .. 10
      var d = x < 7 ? 6 - x : x - 7
      pixel(x, 8 + bas, onde < 9 && (d == onde || d == onde - 3) ? 0xFFFFFF : 0x4080D8)
      if onde < 9 && d == onde - 1 pixel(x, 7 + bas, 0x90C0F0) end
    end
    return t > 11000
  end
end

class Sabres
  var c, luke, vador

  def init(c)
    self.c = c
    self.luke = c.dessin([".jj..", ".ss..", ".kk..", "kkkss", "kkk..", ".kk..", ".kkk.", ".k.k.", "kk.kk"])
    self.vador = c.dessin(["..kk.", ".kkkk", ".kkk.", "kkkkk", ".kkkk", "..kkk", ".kkkk", ".kkkk", ".kkkk"])
  end

  def lame(x, y, sens, angle, coeur, halo)
    var a = angle * math.pi / 180
    var bx = int(x + sens * 10 * math.cos(a))
    var by = int(y - 10 * math.sin(a))
    if angle > 40
      line(x - 1, y, bx - 1, by, halo)
      line(x + 1, y, bx + 1, by, halo)
    else
      line(x, y - 1, bx, by - 1, halo)
      line(x, y + 1, bx, by + 1, halo)
    end
    line(x, y, bx, by, coeur)
  end

  def image(t, dt)
    for y : 0 .. 15
      line(0, y, 51, y, self.c.teinte(0xB04810, [8, 12, 18, 26, 36, 46, 56, 62, 62, 56, 46, 36, 28, 20][y < 14 ? y : 13]))
    end
    for x : 0 .. 5
      line(4 + x * 9, 0, 4 + x * 9, 13, 0x200C04)
    end
    rect_fill(0, 14, 52, 2, 0x100804)
    var fin = t > 8800
    var p = fin ? 0.0 : (t % 800) / 800.0
    var k = fin ? 0 : t / 800
    var poses = [40, 8, 62, 25, -12, 50]
    var angle = poses[k % 6] + (poses[(k + 1) % 6] - poses[k % 6]) * p + 45 * math.sin(p * math.pi)
    var g = int(4 * math.sin(t / 1500.0))
    var recul = int(2.5 * math.sin(p * math.pi))
    var xl = 12 + g - recul
    var xr = 35 + g + recul
    if fin
      var e = t - 8800
      if e < 150 clear(0xFFFFFF) end
      xl -= clamp(e / 90, 0, 8)
      xr += clamp(e / 90, 0, 8)
      angle = 88
    end
    self.c.poser(self.luke, xl, 5, false)
    self.c.poser(self.vador, xr, 5, false)
    self.lame(xl + 5, 8, 1, angle, 0xC0E4FF, 0x2060E0)
    self.lame(xr - 1, 8, -1, angle, 0xFFC8B8, 0xE01808)
    line(xl + 5, 15, xl + 12, 15, 0x102860)
    line(xr - 8, 15, xr - 1, 15, 0x601008)
    if !fin && (p < 0.14 || p > 0.95)
      var cx = (xl + xr + 4) / 2
      var cy = int(8 - 8 * math.sin(angle * math.pi / 180))
      circle_fill(cx, cy, 1, 0xFFFFFF)
      for n : 0 .. 5 pixel(cx + math.rand() % 9 - 4, cy + math.rand() % 7 - 3, 0xFFF0A0) end
    end
    if fin && t > 9300 && self.c.heure != ""
      font("matrix-chunky6")
      var h = self.c.heure
      var x = (52 - text_ink_width(h)) / 2
      text(x + 1, 8, h, 0x000000)
      text(x, 7, [[h[0..1], 0x70B8FF], [":", 0xFFFFFF], [h[3..4], 0xFF5040]], 0xFFFFFF)
    end
    return t > 12200
  end
end

class Requin
  var c, aileron, nageur, bouts

  def init(c)
    self.c = c
    self.aileron = c.dessin(["v....", "vv...", "vvv..", "vvvv.", "vvvvv"])
    self.nageur = [c.dessin(["s...", ".ss.", ".ss."]), c.dessin(["...s", ".ss.", ".ss."])]
    self.bouts = []
    for k : 0 .. 25
      self.bouts.push([math.rand() % 25 - 12, -10 - math.rand() % 22, k % 3 == 0 ? 0xFFFFFF : 0xA0D0F0])
    end
  end

  def image(t, dt)
    for y : 0 .. 7
      line(0, y, 51, y, [0x281848, 0x402050, 0x602850, 0x88344C, 0xB04840, 0xD86830, 0xF08C28, 0xFFB038][y])
    end
    self.c.disque(9, 7, 3, 0xFFE890)
    var mord = 7600
    var p = clamp(t * 1000 / mord, 0, 1000) / 1000.0
    var x = int(-10 + 44 * (0.35 * p + 0.65 * p * p))
    if t > mord x = 34 + (t - mord - 900) / 70 end
    if t < mord || t > mord + 900
      self.c.poser(self.aileron, x, 4 + ((t / 420) % 2), false)
    end
    for y : 8 .. 15
      line(0, y, 51, y, [0x1C70A0, 0x145C90, 0x104C80, 0x0C4070, 0x0A3460, 0x082A50, 0x062244, 0x041A38][y - 8])
    end
    for k : 0 .. 51
      if (k * 3 + t / 160) % 13 < 3 pixel(k, 8, 0x80C8E0) end
      if (k * 5 - t / 300 + 600) % 17 < 2 pixel(k, 10, 0x2C80B0) end
    end
    # The shark's shadow below the surface.
    if t < mord || t > mord + 900
      var o = 0x06203C
      rect_fill(x - 6, 11, 17, 2, o)
      rect_fill(x - 3, 10, 12, 4, o)
      line(x - 9, 9, x - 7, 11, o)
      line(x - 9, 14, x - 7, 12, o)
      pixel(x + 11, 12, o)
    end
    if t < mord
      var panique = t > 5600 ? 90 : 320
      self.c.poser(self.nageur[(t / panique) % 2], 38, 6 + (t / 700) % 2, false)
      line(37, 9, 42, 9, 0x80C8E0)
    elif t < mord + 1100
      var q = (t - mord) / 1000.0
      for b : self.bouts
        pixel(int(39 + b[0] * q), int(8 + b[1] * q + 32 * q * q), b[2])
      end
    else
      for k : 0 .. 3
        var y = 15 - (t / 120 + k * 4) % 8
        if t < 10000 pixel(38 + k + (t / 300 + k) % 2, y, 0x90D0F0) end
      end
    end
    return t > 11200
  end
end

class Fantomes
  var c, fantome, chasseur

  def init(c)
    self.c = c
    self.fantome = c.dessin([
      "...ggggg...",
      "..ggggggg..",
      ".gwwgggwwg.",
      ".gwkgggwkg.",
      "ggggggggggg",
      "ggkkkkkkkgg",
      "g.grrrrrg.g",
      "..ggggggg..",
      "...gg.gg..."])
    self.chasseur = c.dessin([".bb.", ".ss.", "Kjjj", "Kjjs", "Kjj.", ".jj.", ".jj.", ".kk."])
  end

  def rayon(t, x0, y0, x1, y1, ton)
    var px = x0
    var py = y0
    for k : 1 .. 10
      var x = x0 + (x1 - x0) * k / 10
      var y = y0 + (y1 - y0) * k / 10
      if k < 10 y += int(2.4 * math.sin(k * 1.9 + t / 55.0 + ton)) end
      line(px, py, x, y, (k + t / 60) % 4 == 0 ? 0xFFF0B0 : 0xFF7010)
      if (k + t / 45) % 3 == 0 pixel(x, y + 1, 0x50A0FF) end
      px = x
      py = y
    end
  end

  def image(t, dt)
    clear(0x06040E)
    for x : 0 .. 51
      var h = 4 + (x / 6 * 5) % 6
      if x % 6 != 5
        line(x, 14 - h, x, 13, 0x100C20)
        if x % 3 == 1 && (x * 7) % 5 < 2 pixel(x, 16 - h, 0x605018) end
      end
    end
    rect_fill(0, 14, 52, 2, 0x18161E)
    var gx = 33 + int(5 * math.sin(t / 500.0))
    var gy = 1 + int(2 * math.sin(t / 330.0) + 1)
    var ech = 1.0
    var q = clamp((t - 5600) / 2400.0, 0, 1)
    if t > 5600
      ech = 1 - 0.85 * q
      gx = int(33 + (27 - 33) * q + math.rand() % 2)
      gy = int(1 + 11 * q)
    end
    # The trap opens: a cone of light rises from the ground.
    if t > 5200 && t < 8300
      for y : 0 .. 12
        var l = (13 - y) * 2 / 3 + 1
        line(28 - l, y, 28 + l, y, (y + t / 50) % 3 == 0 ? 0x706430 : 0x4C4420)
      end
    end
    if t < 8000
      var d = self.fantome
      var k = 0
      while k < size(d)
        pixel(int(gx + d[k] * ech), int(gy + d[k + 1] * ech), d[k + 2])
        k += 3
      end
      if t > 1500
        var cx = int(gx + 5 * ech)
        var cy = int(gy + 4 * ech)
        self.rayon(t, 6, 10, cx, cy, 0)
        self.rayon(t, 11, 10, cx, cy, 2)
      end
    end
    self.c.poser(self.chasseur, 2, 7, false)
    self.c.poser(self.chasseur, 7, 7, false)
    rect_fill(25, 13, 7, 2, 0x202020)
    for k : 0 .. 6 if k % 2 == 0 pixel(25 + k, 13, 0xFFC810) end end
    if t > 8000 && t < 8140
      clear(0xFFFFE0)
    elif t > 8140
      pixel(28, 14, (t / 200) % 2 == 0 ? 0xFF1008 : 0x400804)
      for k : 0 .. 4
        var y = 12 - (t / 130 + k * 3) % 9
        if t < 10500 pixel(26 + k + (y + k) % 2, y, y > 8 ? 0x707078 : 0x383840) end
      end
      if t > 8700 self.c.texte(self.c.heure, 8, 0x70FF70) end
    end
    return t > 11800
  end
end

class Indiana
  var c, courses

  def init(c)
    self.c = c
    var haut = [".bbb.", "bbbbb", ".ss..", "bMMb.", ".MMs."]
    self.courses = [
      c.dessin(haut + [".bb..", "b..b.", "b...b"]),
      c.dessin(haut + [".bb..", ".bb..", "..b.."])]
  end

  def image(t, dt)
    var s = t / 38
    for y : 0 .. 15
      for x : 0 .. 51
        var b = (x + s + (y / 4 % 2) * 4) / 8
        var joint = y % 4 == 3 || (x + s + (y / 4 % 2) * 4) % 8 == 0
        pixel(x, y, y > 13 ? (joint ? 0x3C2810 : 0x58401C) : joint ? 0x140C06 : [0x2C1C0C, 0x241608, 0x342210][(b * 5 + y / 4 * 3) % 3])
      end
    end
    for k : 0 .. 1
      var x = 70 - (s + k * 40) % 80
      pixel(x, 5, (t / 90) % 2 == 0 ? 0xFFE060 : 0xFF9010)
      pixel(x, 4, 0xFF7008)
      line(x, 6, x, 7, 0x6A4420)
    end
    var sortie = clamp((t - 7600) / 60, 0, 60)
    if sortie > 0
      rect_fill(52 - sortie, 0, sortie, 14, t > 9300 ? 0x203018 : 0x70B0E0)
      if t <= 9300 rect_fill(52 - sortie, 10, sortie, 4, 0x3C9030) end
    end
    var bx = 8.0 + 3 * math.sin(t / 700.0)
    if t > 8800 bx += (t - 8800) / 38.0 end
    var ix = 22 + int(3 * math.sin(t / 520.0))
    if t > 7900 ix += (t - 7900) / 32 end
    var saute = t % 2600 > 2200 && t < 7600 ? 2 : 0
    self.c.poser(self.courses[(t / 110) % 2], ix, 6 - saute, false)
    # The boulder: a shaded sphere with turning cracks.
    var cx = int(bx)
    self.c.disque(cx, 7, 7, 0x4C4640)
    self.c.disque(cx - 1, 6, 5, 0x787068)
    circle_fill(cx - 2, 5, 2, 0x989088)
    for k : 0 .. 5
      var a = t / 210.0 + k * 1.047
      var r = k % 2 == 0 ? 5.2 : 3.0
      pixel(int(bx + r * math.cos(a) + 0.5), int(7.5 + r * math.sin(a)), 0x28241E)
      pixel(int(bx + r * math.cos(a + 0.25) + 0.5), int(7.5 + r * math.sin(a + 0.25)), 0x342E28)
    end
    for k : 0 .. 3 pixel(cx - 7 - math.rand() % 5, 13 - math.rand() % 3, 0x80684A) end
    return t > 10800
  end
end

class Terminator
  var c, cible

  def init(c)
    self.c = c
    self.cible = c.dessin([
      "...ooo...", "..ooooo..", "..ooooo..", "...ooo...", ".ooooooo.", "ooooooooo", "ooooooooo",
      "oo.ooo.oo", "oo.ooo.oo", "o..ooo..o", "...ooo...", "..oo.oo..", "..oo.oo..", "..oo.oo..", ".ooo.ooo."])
  end

  def image(t, dt)
    if t < 8600
      for y : 0 .. 15 line(0, y, 51, y, y % 2 == 0 ? 0x3C0202 : 0x280000) end
      line(0, (t / 45) % 16, 51, (t / 45) % 16, 0x681008)
      var x = 39 + int(2 * math.sin(t / 900.0))
      self.c.poser(self.cible, x - 4, 1, false)
      # The sight searches, then locks on.
      var q = clamp((t - 1500) / 1800.0, 0, 1)
      var l = int(12 - 6 * q)
      var vx = int(x + (1 - q) * 7 * math.sin(t / 210.0))
      var ton = q >= 1 && (t / 160) % 2 == 0 ? 0xFFFFFF : 0xFF7060
      for s : [-1, 1]
        line(vx + s * l, 0, vx + s * l, 3, ton)
        line(vx + s * l, 12, vx + s * l, 15, ton)
        line(vx + s * l, 0, vx + s * (l - 3), 0, ton)
        line(vx + s * l, 15, vx + s * (l - 3), 15, ton)
      end
      var e = t < 1700 ? ["SCAN", str(clamp(t / 17, 0, 99)) + "%"] : t < 3400 ? ["HUMAN", "YES"] : t < 5100 ? ["TARGET", "100%"] : [self.c.date, self.c.heure]
      font("matrix-chunky6")
      text(0, 7, e[0], 0xFFC0B0)
      text(0, 15, e[1], (t / 200) % 4 == 0 ? 0xC05040 : 0xFFFFFF)
      return false
    end
    clear()
    var passe = t - 8600
    if passe < 2600
      self.c.texte("I'LL BE", 7, 0xFF3018)
      self.c.texte("BACK", 15, 0xFF3018)
    else
      var f = clamp(100 - (passe - 2700) / 12, 0, 100)
      circle_fill(26, 8, 3, self.c.teinte(0x500000, f))
      circle_fill(26, 8, 2, self.c.teinte(0xC00800, f))
      circle_fill(26, 8, 1, self.c.teinte(0xFF5030, f))
    end
    return passe > 4000
  end
end

class Tron
  var c, grille, motos, prochain, perdu, fin

  def init(c)
    self.c = c
    self.grille = []
    for k : 0 .. 207 self.grille.push(0) end
    var y = 1 + math.rand() % 6
    # x, y, direction (0 right, 1 down, 2 left, 3 up)
    self.motos = [[2, y, 0], [23, 7 - y, 2]]
    self.grille[y * 26 + 2] = 1
    self.grille[(7 - y) * 26 + 23] = 2
    self.prochain = 600
    self.perdu = 0
    self.fin = 0
  end

  # Number of free cells ahead in one direction.
  def libre(x, y, d)
    var dx = [1, 0, -1, 0][d]
    var dy = [0, 1, 0, -1][d]
    var n = 0
    x += dx
    y += dy
    while x >= 0 && x < 26 && y >= 0 && y < 8 && self.grille[y * 26 + x] == 0
      n += 1
      x += dx
      y += dy
    end
    return n
  end

  def avancer(t)
    for m : 0 .. 1
      var a = self.motos[m]
      var devant = self.libre(a[0], a[1], a[2])
      if devant == 0 || math.rand() % 100 < (devant < 3 ? 35 : 9)
        var g = (a[2] + 3) % 4
        var d = (a[2] + 1) % 4
        var ng = self.libre(a[0], a[1], g)
        var nd = self.libre(a[0], a[1], d)
        if ng > 0 || nd > 0
          a[2] = ng > nd ? g : nd > ng ? d : math.rand() % 2 == 0 ? g : d
          devant = ng > nd ? ng : nd
        end
      end
      if devant == 0
        self.perdu = m + 1
        self.fin = t
        return
      end
      a[0] += [1, 0, -1, 0][a[2]]
      a[1] += [0, 1, 0, -1][a[2]]
      self.grille[a[1] * 26 + a[0]] = m + 1
    end
  end

  def image(t, dt)
    clear(0x000206)
    for x : 0 .. 12 line(x * 4, 0, x * 4, 15, 0x001020) end
    for y : 0 .. 3 line(0, y * 4, 51, y * 4, 0x001020) end
    if self.fin == 0 && t > self.prochain
      self.prochain = t + 85
      self.avancer(t)
    end
    var passe = self.fin > 0 ? t - self.fin : 0
    var k = 0
    for y : 0 .. 7
      for x : 0 .. 25
        var g = self.grille[k]
        if g > 0 && !(g == self.perdu && passe > 300 && (k * 7) % 13 < passe / 60)
          var flash = self.fin > 0 && g != self.perdu && (passe / 150) % 2 == 0
          rect_fill(x * 2, y * 2, 2, 2, passe > 900 ? (g == 1 ? 0x002C40 : 0x401800) : flash ? (g == 1 ? 0xB0F8FF : 0xFFE0B0) : g == 1 ? 0x0090C8 : 0xD05808)
        end
        k += 1
      end
    end
    for m : 0 .. 1
      if self.perdu != m + 1 || passe < 60
        rect_fill(self.motos[m][0] * 2, self.motos[m][1] * 2, 2, 2, 0xFFFFFF)
      end
    end
    if self.fin > 0 && passe < 500
      var a = self.motos[self.perdu - 1]
      circle(a[0] * 2, a[1] * 2, passe / 45, 0xFFFFFF)
      circle(a[0] * 2, a[1] * 2, passe / 70, self.perdu == 1 ? 0x40D0FF : 0xFF9030)
    end
    if passe > 900
      self.c.texte(self.c.heure, 10, self.perdu == 1 ? 0xFFB060 : 0x80F0FF)
    end
    return passe > 3600
  end
end

class Titanic
  var c, navire

  def init(c)
    self.c = c
    self.navire = c.dessin([
      "......OO....OO....OO....OO........",
      "......oO....oO....oO....oO........",
      "....LLLLLLLLLLLLLLLLLLLLLLLL......",
      "...LjLjLjLjLjLjLjLjLjLjLjLjLL.....",
      "vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv",
      ".vjvvjvvjvvjvvjvvjvvjvvjvvjvvjvvv.",
      "..MMMMMMMMMMMMMMMMMMMMMMMMMMMMMM.."])
  end

  def image(t, dt)
    clear(0x02040E)
    self.c.etoiles(t, 16, 9)
    var choc = 4600
    var x = t < choc ? -34 + 41 * t / choc : 7
    if t > choc && t < choc + 500 x += (t / 60) % 2 end
    for k : 0 .. 11
      var h = [2, 4, 5, 8, 9, 7, 6, 8, 5, 4, 3, 2][k]
      line(40 + k, 13 - h, 40 + k, 13, k < 5 ? 0xC0E0F0 : 0x7098B8)
    end
    var pente = clamp((t - 5600) / 6500.0, 0, 0.5)
    var coule = t > 6800 ? (t - 6800) * (t - 6800) / 1900000.0 : 0.0
    var noir = t > 9600 || (t > 8900 && (t / 110) % 3 == 0)
    var d = self.navire
    var k = 0
    while k < size(d)
      var c = d[k + 2]
      if c == 0xFFF8C0 && noir c = 0x202428 end
      var y = int(5.5 + d[k + 1] + (d[k] - 12) * pente + coule)
      if y < 14 pixel(x + d[k], y, c) end
      k += 3
    end
    if t < 8200
      for f : 0 .. 3
        for n : 0 .. 2
          var r = (t / 200 + n * 3 + f) % 8
          pixel(x + 6 + f * 6 - r / 2, int(4 - r / 2 + (f * 6 - 6) * pente + coule), r < 4 ? 0x50505C : 0x282830)
        end
      end
    end
    for y : 12 .. 15 line(0, y, 51, y, [0x0C2A4C, 0x0A2442, 0x081C36, 0x06142A][y - 12]) end
    for n : 0 .. 51
      if (n * 3 + t / 220) % 11 < 2 pixel(n, 12, 0x3C6C98) end
      if (n * 5 + 900 - t / 350) % 19 < 2 pixel(n, 14, 0x1C4468) end
    end
    if t > 10400 && t < 12200
      for n : 0 .. 4 pixel(14 + n * 5 + (t / 200 + n) % 2, 15 - (t / 150 + n * 2) % 4, 0x80B0D0) end
    end
    return t > 12600
  end
end

class Cinema
  var classes, cles, sac, film, debut, avant, finie
  var heure, date, mois, couleurs

  def init(classes)
    self.classes = classes
    self.cles = ["delorean", "et", "trench", "jurassic", "lightsabers", "jaws", "ghostbusters", "indiana", "terminator", "tron", "titanic"]
    self.mois = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
    self.couleurs = {
      "k": 0x060608, "K": 0x181818, "w": 0xFFFFFF, "W": 0x808890, "S": 0xA8B0B8, "L": 0xD8E0E8, "D": 0x303438,
      "v": 0x505864, "b": 0x6A4420, "B": 0x2878FF, "r": 0xFF1808, "j": 0xFFF8C0, "s": 0xE0A070, "g": 0x58E048,
      "M": 0x98281C, "o": 0x901008, "O": 0xE08030}
    self.sac = []
    self.heure = ""
    self.date = ""
    self.film = nil
    self.avant = now_ms()
    self.loop()
  end

  def loop()
    if hour() < 0 return end
    self.date = self.mois[month() - 1] + " " + str(day())
    self.heure = (hour() < 10 ? "0" : "") + str(hour()) + (minute() < 10 ? ":0" : ":") + str(minute())
  end

  # Tools for the movies ------------------------------------------------------------

  # Text drawing -> flat list x, y, colour; a dot stays transparent.
  def dessin(lignes)
    var r = []
    for y : 0 .. size(lignes) - 1
      for x : 0 .. size(lignes[y]) - 1
        var v = self.couleurs.find(lignes[y][x])
        if v != nil
          r.push(x)
          r.push(y)
          r.push(v)
        end
      end
    end
    return r
  end

  def poser(d, px, py, blanc)
    var k = 0
    while k < size(d)
      pixel(px + d[k], py + d[k + 1], blanc ? 0xFFFFFF : d[k + 2])
      k += 3
    end
  end

  def teinte(c, p)
    return rgb((c >> 16) * p / 100, ((c >> 8) & 255) * p / 100, (c & 255) * p / 100)
  end

  # Filled disc with even edges (circle_fill leaves a lone pixel at the top and sides).
  def disque(cx, cy, rayon, couleur)
    for y : -rayon .. rayon
      var l = int(math.sqrt((rayon + 0.45) * (rayon + 0.45) - y * y))
      line(cx - l, cy + y, cx + l, cy + y, couleur)
    end
  end

  def etoiles(t, n, bas)
    for k : 0 .. n - 1
      pixel((k * 37 + 11) % 52, (k * 23 + k / 3 * 5 + 2) % bas, (k * 5 + t / 450) % 9 == 0 ? 0x282838 : 0x7880A0)
    end
  end

  def texte(s, y, couleur)
    font("matrix-chunky6")
    var x = (52 - text_ink_width(s)) / 2
    text(x + 1, y + 1, s, 0x000000)
    text(x, y, s, couleur)
  end

  def heure_grande(couleur)
    font("matrix-chunky8")
    var x = (52 - text_ink_width(self.heure)) / 2
    for dx : -1 .. 1
      for dy : -1 .. 1 text(x + dx, 12 + dy, self.heure, 0x000000) end
    end
    text(x, 12, self.heure, couleur)
  end

  # Date in amber and time in green, like the time circuits.
  def circuits(y)
    font("matrix-chunky6")
    var l = text_width(self.date) + 3
    var total = l + text_ink_width(self.heure)
    if total > 52
      self.texte(self.heure, y, 0x40FF50)
      return
    end
    text((52 - total) / 2, y, self.date, 0xFFA018)
    text((52 - total) / 2 + l, y, self.heure, 0x40FF50)
  end

  # Screening ----------------------------------------------------------------------

  # Drawn without repeats: every movie switched on plays before one comes back.
  def choisir()
    var voulu = store.get("movie")
    for k : 0 .. size(self.cles) - 1
      if self.cles[k] == voulu return k end
    end
    if size(self.sac) == 0
      for k : 0 .. size(self.cles) - 1
        if store.get(self.cles[k]) self.sac.push(k) end
      end
    end
    if size(self.sac) == 0 return -1 end
    var n = math.rand() % size(self.sac)
    var k = self.sac[n]
    self.sac.remove(n)
    return k
  end

  def lancer()
    var k = self.choisir()
    self.film = k < 0 ? nil : self.classes[k](self)
    self.debut = now_ms()
    self.avant = self.debut
    self.finie = false
  end

  def should_show()
    if store.get("movie") != "random" return true end
    for k : self.cles
      if store.get(k) return true end
    end
    return false
  end

  def on_show()
    self.lancer()
  end

  # Maximum time: the page moves on by itself when the movie ends.
  def duration()
    return store.get("next_page") ? 45000 : 0
  end

  def draw()
    if self.film == nil
      self.lancer()
      if self.film == nil return end
    end
    var t = now_ms()
    var dt = clamp(t - self.avant, 0, 100)
    self.avant = t
    if self.film.image(t - self.debut, dt)
      if store.get("next_page") && !self.finie
        self.finie = true
        rotation.next()
      elif !store.get("next_page")
        self.lancer()
      end
    end
    # Page still shown after the movie (rotation paused): next movie.
    if self.finie && t - self.debut > 50000
      self.lancer()
    end
  end
end

return Cinema([DeLorean, Velo, Tranchee, Jurassic, Sabres, Requin, Fantomes, Indiana, Terminator, Tron, Titanic])
