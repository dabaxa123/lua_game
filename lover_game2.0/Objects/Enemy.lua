newAnimation = require('../Scripts/newAnimation')
local BaseObject = require('./Objects/BaseObject')

local Enemy = {}
Enemy.__index = Enemy
setmetatable(Enemy, {__index = BaseObject})

function Enemy:new(x, y, target)
    local self = BaseObject:new(x, y, nil)
    setmetatable(self, Enemy)
    
    -- Parameters
    self.hp = 70
    self.attack_delay = 0.7
    
    -- Movement
    self.speed = 200
    self.dir = 0.0
    self.target = target
    
    -- Animation
    self.animiation = nil
    self.animationSpeed = 9.6
    self.destroyed = false
    
    return self
end

function Enemy:load()
    self.png = love.graphics.newImage("/Sprites/Run.png")
    self.animation = newAnimation(self.png, 128, 128, 10)
    
    self.width = self.animation.width
    self.height = self.animation.height
    self.offset_x = self.animation.width / 2
    self.offset_y = self.animation.height / 2

    self:setHitbox(42, 58, 0, 20)
end

function Enemy:setTarget(target)
    self.target = target
end

function Enemy:update(dt)
    if not self.target then
        return
    end

    local dx = self.target.x - self.x
    local dy = self.target.y - self.y

    self.dir = math.atan2(dy, dx)

    local distance = math.sqrt(dx * dx + dy * dy)
    if distance > 5 then
        self.x = self.x + math.cos(self.dir) * self.speed * dt
        self.y = self.y + math.sin(self.dir) * self.speed * dt
    end

    self.animation.currentTime = self.animation.currentTime + dt * self.animationSpeed
    if self.animation.currentTime >= self.animation.duration then
        self.animation.currentTime = 0
    end
end

function Enemy:draw()
    local spriteNum = math.floor(self.animation.currentTime / self.animation.duration * #self.animation.quads) + 1
    local facing = 1
    if math.cos(self.dir) < 0 then facing = -1 end
    
    love.graphics.draw(self.animation.spriteSheet, self.animation.quads[spriteNum], self.x, self.y, 0, facing, 1, self.offset_x, self.offset_y)
end

return Enemy
