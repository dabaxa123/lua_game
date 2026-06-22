newAnimation = require('../Scripts/newAnimation')
local BaseObject = require('./Objects/BaseObject')

local Wizard = {}
Wizard.__index = Wizard
setmetatable(Wizard, {__index = BaseObject})

function Wizard:new(x, y, controls)
    local self = BaseObject:new(x, y, nil)
    setmetatable(self, Wizard)
    
    -- Parameters
    self.hp = 100
    self.mana = 200
    self.attack_delay = 0.7
    self.delay = 0

    -- Movement
    self.speed = 300
    self.dir = 0.0
    self.controls = controls or {
        up = "w",
        down = "s",
        left = "a",
        right = "d"
    }

    -- Facts
    self.just_moved = false
    self.facing_h = 1
    self.facing_v = 1

    -- Animation
    self.animiation = nil
    self.animationSpeed = 7.8
    
    return self
end

function Wizard:load()
    self.idle_image = love.graphics.newImage("/Sprites/inako_Idle.png")
    self.idle_animation = newAnimation(self.idle_image, 128, 128, 7)

    self.walk_image = love.graphics.newImage("/Sprites/inako_Walk.png")
    self.walk_animation = newAnimation(self.walk_image, 128, 128, 12)

    self.idle_back_image = love.graphics.newImage("/Sprites/inako_Idle.png")
    self.idle_back_animation = newAnimation(self.idle_back_image, 128, 128, 7)

    self.walk_back_image = love.graphics.newImage("/Sprites/inako_Walk.png")
    self.walk_back_animation = newAnimation(self.walk_back_image, 128, 128, 12)

    self.width = self.idle_animation.width
    self.height = self.idle_animation.height
    self.offset_x = self.width / 2
    self.offset_y = self.height / 2

    self:setHitbox(42, 64, 0, 18)
end

function Wizard:update(dt)
    local move_v = 0
    local move_h = 0

    if love.keyboard.isDown(self.controls.up) then
        move_v = move_v - 1
    end
    if love.keyboard.isDown(self.controls.down) then
        move_v = move_v + 1
    end
    if love.keyboard.isDown(self.controls.left) then
        move_h = move_h - 1
    end
    if love.keyboard.isDown(self.controls.right) then
        move_h = move_h + 1
    end

    local just_moved = move_v ~= 0 or move_h ~= 0
    
    if just_moved then
        self.dir = math.atan2(move_v, move_h)
        self.x = self.x + math.cos(self.dir) * self.speed * dt
        self.y = self.y + math.sin(self.dir) * self.speed * dt
        self.animiation = self.walk_animation

        if move_h ~= 0 then
            self.facing_h = move_h
        end

        if move_v ~= 0 then
            self.facing_v = move_v

            if move_v < 0 then
                self.animiation = self.walk_back_animation
            end
        end
    else 
        if self.facing_v < 0 then
            self.animiation = self.idle_back_animation
        else
            self.animiation = self.idle_animation
        end
    end 

    self.animiation.currentTime = self.animiation.currentTime + dt * self.animationSpeed
    if self.animiation.currentTime >= self.animiation.duration then
        self.animiation.currentTime = 0
    end

    -- მოთამაშე ეკრანიდან აღარ გავა
    self.x = math.max(40, math.min(self.x, love.graphics.getWidth() - 40))
    self.y = math.max(40, math.min(self.y, love.graphics.getHeight() - 40))
end

function Wizard:draw()
    local spriteNum = math.floor(self.animiation.currentTime / self.animiation.duration * #self.animiation.quads) + 1
    
    love.graphics.draw(self.animiation.spriteSheet, self.animiation.quads[spriteNum], self.x, self.y, 0, self.facing_h, 1, self.offset_x, self.offset_y)
end

return Wizard
