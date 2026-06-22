local BaseObject = require('./Objects/BaseObject')

local Tree = {}
Tree.__index = Tree
setmetatable(Tree, {__index = BaseObject})

function Tree:new(x, y)
    local self = BaseObject:new(x, y, "Sprites/tree.png")
    setmetatable(self, Tree)
    
    return self
end

function Tree:update(dt)
end


return Tree