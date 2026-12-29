return {
  version = "1.11",
  luaversion = "5.1",
  tiledversion = "1.12.2",
  class = "",
  orientation = "orthogonal",
  renderorder = "right-down",
  width = 96,
  height = 11,
  tilewidth = 32,
  tileheight = 32,
  nextlayerid = 5,
  nextobjectid = 47,
  backgroundcolor = { 58, 58, 110 },
  properties = {},
  tilesets = {
    {
      name = "cave",
      firstgid = 1,
      class = "",
      tilewidth = 32,
      tileheight = 32,
      spacing = 0,
      margin = 0,
      columns = 10,
      image = "../sprites/Tileset.png",
      imagewidth = 320,
      imageheight = 192,
      objectalignment = "unspecified",
      tilerendersize = "tile",
      fillmode = "stretch",
      tileoffset = {
        x = 0,
        y = 0
      },
      grid = {
        orientation = "orthogonal",
        width = 32,
        height = 32
      },
      properties = {},
      wangsets = {},
      tilecount = 60,
      tiles = {}
    },
    {
      name = "spikes",
      firstgid = 61,
      class = "",
      tilewidth = 32,
      tileheight = 32,
      spacing = 0,
      margin = 0,
      columns = 1,
      image = "../sprites/enemies/Obstacles/Spike/spikes-brown-32x32.png",
      imagewidth = 32,
      imageheight = 32,
      objectalignment = "unspecified",
      tilerendersize = "tile",
      fillmode = "stretch",
      tileoffset = {
        x = 0,
        y = 0
      },
      grid = {
        orientation = "orthogonal",
        width = 32,
        height = 32
      },
      properties = {},
      wangsets = {},
      tilecount = 1,
      tiles = {
        {
          id = 0,
          properties = {
            ["hazard"] = "spike"
          }
        }
      }
    },
    {
      name = "preview_player_spawn",
      firstgid = 62,
      class = "",
      tilewidth = 32,
      tileheight = 32,
      spacing = 0,
      margin = 0,
      columns = 1,
      image = "../editor/previews/player_spawn.png",
      imagewidth = 32,
      imageheight = 32,
      objectalignment = "bottomleft",
      tilerendersize = "tile",
      fillmode = "stretch",
      tileoffset = {
        x = 0,
        y = 0
      },
      grid = {
        orientation = "orthogonal",
        width = 32,
        height = 32
      },
      properties = {},
      wangsets = {},
      tilecount = 1,
      tiles = {}
    },
    {
      name = "preview_owlet_monster",
      firstgid = 63,
      class = "",
      tilewidth = 32,
      tileheight = 32,
      spacing = 0,
      margin = 0,
      columns = 1,
      image = "../editor/previews/owlet_monster.png",
      imagewidth = 32,
      imageheight = 32,
      objectalignment = "bottomleft",
      tilerendersize = "tile",
      fillmode = "stretch",
      tileoffset = {
        x = 0,
        y = 0
      },
      grid = {
        orientation = "orthogonal",
        width = 32,
        height = 32
      },
      properties = {},
      wangsets = {},
      tilecount = 1,
      tiles = {}
    },
    {
      name = "mutated_owlet",
      firstgid = 64,
      class = "",
      tilewidth = 48,
      tileheight = 48,
      spacing = 0,
      margin = 0,
      columns = 1,
      image = "../sprites/enemies/Mutated Owlet/Preview.png",
      imagewidth = 48,
      imageheight = 48,
      objectalignment = "bottomleft",
      tilerendersize = "tile",
      fillmode = "stretch",
      tileoffset = {
        x = 0,
        y = 0
      },
      grid = {
        orientation = "orthogonal",
        width = 48,
        height = 48
      },
      properties = {},
      wangsets = {},
      tilecount = 1,
      tiles = {}
    },
    {
      name = "cherry",
      firstgid = 65,
      class = "",
      tilewidth = 32,
      tileheight = 32,
      spacing = 0,
      margin = 0,
      columns = 17,
      image = "../sprites/PowerUps/Cherries.png",
      imagewidth = 544,
      imageheight = 32,
      objectalignment = "bottomleft",
      tilerendersize = "tile",
      fillmode = "stretch",
      tileoffset = {
        x = 0,
        y = 0
      },
      grid = {
        orientation = "orthogonal",
        width = 32,
        height = 32
      },
      properties = {},
      wangsets = {},
      tilecount = 17,
      tiles = {}
    },
    {
      name = "preview_crumbling_platform",
      firstgid = 82,
      class = "",
      tilewidth = 64,
      tileheight = 16,
      spacing = 0,
      margin = 0,
      columns = 1,
      image = "../editor/previews/crumbling_platform.png",
      imagewidth = 64,
      imageheight = 16,
      objectalignment = "bottomleft",
      tilerendersize = "tile",
      fillmode = "stretch",
      tileoffset = {
        x = 0,
        y = 0
      },
      grid = {
        orientation = "orthogonal",
        width = 64,
        height = 16
      },
      properties = {},
      wangsets = {},
      tilecount = 1,
      tiles = {}
    },
    {
      name = "parasite_dude",
      firstgid = 83,
      class = "",
      tilewidth = 48,
      tileheight = 48,
      spacing = 0,
      margin = 0,
      columns = 1,
      image = "../sprites/enemies/Parasite Dude/Idle.png",
      imagewidth = 48,
      imageheight = 48,
      objectalignment = "bottomleft",
      tilerendersize = "tile",
      fillmode = "stretch",
      tileoffset = {
        x = 0,
        y = 0
      },
      grid = {
        orientation = "orthogonal",
        width = 48,
        height = 48
      },
      properties = {},
      wangsets = {},
      tilecount = 1,
      tiles = {}
    },
    {
      name = "preview_dude_monster",
      firstgid = 84,
      class = "",
      tilewidth = 32,
      tileheight = 32,
      spacing = 0,
      margin = 0,
      columns = 1,
      image = "../editor/previews/dude_monster.png",
      imagewidth = 32,
      imageheight = 32,
      objectalignment = "bottomleft",
      tilerendersize = "tile",
      fillmode = "stretch",
      tileoffset = {
        x = 0,
        y = 0
      },
      grid = {
        orientation = "orthogonal",
        width = 32,
        height = 32
      },
      properties = {},
      wangsets = {},
      tilecount = 1,
      tiles = {}
    }
  },
  layers = {
    {
      type = "tilelayer",
      x = 0,
      y = 0,
      width = 96,
      height = 11,
      id = 1,
      name = "ground",
      class = "",
      visible = true,
      opacity = 1,
      offsetx = 0,
      offsety = 0,
      parallaxx = 1,
      parallaxy = 1,
      properties = {
        ["collidable"] = true
      },
      encoding = "lua",
      data = {
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 12, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 12, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 12, 12, 0, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 2, 2, 2, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2,
        12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 0, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12
      }
    },
    {
      type = "tilelayer",
      x = 0,
      y = 0,
      width = 96,
      height = 11,
      id = 2,
      name = "obstacles",
      class = "",
      visible = true,
      opacity = 1,
      offsetx = 0,
      offsety = 0,
      parallaxx = 1,
      parallaxy = 1,
      properties = {},
      encoding = "lua",
      data = {
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 61, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 61, 61, 61, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
      }
    },
    {
      type = "objectgroup",
      draworder = "index",
      id = 3,
      name = "spawn",
      class = "",
      visible = true,
      opacity = 1,
      offsetx = 0,
      offsety = 0,
      parallaxx = 1,
      parallaxy = 1,
      properties = {},
      objects = {
        {
          id = 1,
          name = "player_spawn",
          type = "",
          shape = "rectangle",
          x = 64,
          y = 288,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 62,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 2,
          name = "owlet_monster_spawn",
          type = "",
          shape = "rectangle",
          x = 996.5,
          y = 287.5,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 63,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 3,
          name = "owlet_monster_spawn",
          type = "",
          shape = "rectangle",
          x = 1050.5,
          y = 276,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 63,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 4,
          name = "owlet_monster_spawn",
          type = "",
          shape = "rectangle",
          x = 1113,
          y = 251,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 63,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 5,
          name = "mutated_owlet_spawn",
          type = "",
          shape = "rectangle",
          x = 1174.5,
          y = 241,
          width = 48,
          height = 48,
          rotation = 0,
          opacity = 1,
          gid = 64,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 6,
          name = "cherry",
          type = "",
          shape = "rectangle",
          x = 160,
          y = 288,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 65,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 7,
          name = "cherry",
          type = "",
          shape = "rectangle",
          x = 606,
          y = 270,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 65,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 8,
          name = "cherry",
          type = "",
          shape = "rectangle",
          x = 1376,
          y = 288,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 65,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 9,
          name = "cherry",
          type = "",
          shape = "rectangle",
          x = 1456,
          y = 288,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 65,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 10,
          name = "cherry",
          type = "",
          shape = "rectangle",
          x = 1732,
          y = 285.5,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 65,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 11,
          name = "cherry",
          type = "",
          shape = "rectangle",
          x = 2303.5,
          y = 286,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 65,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 20,
          name = "cherry",
          type = "",
          shape = "rectangle",
          x = 542,
          y = 248.5,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 65,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 21,
          name = "cherry",
          type = "",
          shape = "rectangle",
          x = 476.5,
          y = 273,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 65,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 22,
          name = "cherry",
          type = "",
          shape = "rectangle",
          x = 194.5,
          y = 287,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 65,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 24,
          name = "mutated_owlet_spawn",
          type = "",
          shape = "rectangle",
          x = 1327.5,
          y = 150,
          width = 48,
          height = 48,
          rotation = 0,
          opacity = 1,
          gid = 64,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 25,
          name = "crumbling_platform",
          type = "",
          shape = "rectangle",
          x = 1582,
          y = 255.5,
          width = 64,
          height = 16,
          rotation = 0,
          opacity = 1,
          gid = 82,
          visible = true,
          properties = {
            ["crumble_delay"] = 0.65,
            ["editor_preview"] = true,
            ["respawn_delay"] = 3
          }
        },
        {
          id = 26,
          name = "crumbling_platform",
          type = "",
          shape = "rectangle",
          x = 1619,
          y = 193,
          width = 64,
          height = 16,
          rotation = 0,
          opacity = 1,
          gid = 82,
          visible = true,
          properties = {
            ["crumble_delay"] = 0.65,
            ["editor_preview"] = true,
            ["respawn_delay"] = 3
          }
        },
        {
          id = 27,
          name = "cherry",
          type = "",
          shape = "rectangle",
          x = 1754,
          y = 264,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 65,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 28,
          name = "cherry",
          type = "",
          shape = "rectangle",
          x = 1776.5,
          y = 242,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 65,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 29,
          name = "dude_monster_spawn",
          type = "",
          shape = "rectangle",
          x = 1925,
          y = 285,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 84,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 30,
          name = "owlet_monster_spawn",
          type = "",
          shape = "rectangle",
          x = 1974,
          y = 285,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 63,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 31,
          name = "parasite_dude_spawn",
          type = "",
          shape = "rectangle",
          x = 2050,
          y = 260,
          width = 48,
          height = 48,
          rotation = 0,
          opacity = 1,
          gid = 83,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 32,
          name = "mutated_owlet_spawn",
          type = "",
          shape = "rectangle",
          x = 2098.5,
          y = 258.5,
          width = 48,
          height = 48,
          rotation = 0,
          opacity = 1,
          gid = 64,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 34,
          name = "parasite_dude_spawn",
          type = "",
          shape = "rectangle",
          x = 1463,
          y = 150.5,
          width = 48,
          height = 48,
          rotation = 0,
          opacity = 1,
          gid = 83,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 35,
          name = "cherry",
          type = "",
          shape = "rectangle",
          x = 2194,
          y = 152.5,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 65,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 36,
          name = "cherry",
          type = "",
          shape = "rectangle",
          x = 2194,
          y = 152.5,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 65,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 37,
          name = "cherry",
          type = "",
          shape = "rectangle",
          x = 2194,
          y = 152.5,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 65,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 38,
          name = "cherry",
          type = "",
          shape = "rectangle",
          x = 2165,
          y = 152,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 65,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 39,
          name = "cherry",
          type = "",
          shape = "rectangle",
          x = 2165,
          y = 152,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 65,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 40,
          name = "cherry",
          type = "",
          shape = "rectangle",
          x = 2165,
          y = 152,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 65,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 41,
          name = "cherry",
          type = "",
          shape = "rectangle",
          x = 2140,
          y = 150.5,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 65,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 42,
          name = "cherry",
          type = "",
          shape = "rectangle",
          x = 2140,
          y = 150.5,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 65,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 43,
          name = "cherry",
          type = "",
          shape = "rectangle",
          x = 2140,
          y = 150.5,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 65,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 44,
          name = "crumbling_platform",
          type = "",
          shape = "rectangle",
          x = 2363,
          y = 252,
          width = 64,
          height = 16,
          rotation = 0,
          opacity = 1,
          gid = 82,
          visible = true,
          properties = {
            ["crumble_delay"] = 0.65,
            ["editor_preview"] = true,
            ["respawn_delay"] = 3
          }
        },
        {
          id = 45,
          name = "cherry",
          type = "",
          shape = "rectangle",
          x = 2486,
          y = 220.5,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 65,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        },
        {
          id = 46,
          name = "cherry",
          type = "",
          shape = "rectangle",
          x = 2522,
          y = 221,
          width = 32,
          height = 32,
          rotation = 0,
          opacity = 1,
          gid = 65,
          visible = true,
          properties = {
            ["editor_preview"] = true
          }
        }
      }
    },
    {
      type = "objectgroup",
      draworder = "topdown",
      id = 4,
      name = "hazards",
      class = "",
      visible = true,
      opacity = 1,
      offsetx = 0,
      offsety = 0,
      parallaxx = 1,
      parallaxy = 1,
      properties = {},
      objects = {}
    }
  }
}
