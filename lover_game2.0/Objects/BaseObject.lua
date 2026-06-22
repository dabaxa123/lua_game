local BaseObject = {}
BaseObject.__index = BaseObject

function BaseObject:new(x, y, png_path)
    local self = {}
    setmetatable(self, BaseObject)

    -- Position: x/y არის ობიექტის ცენტრი
    self.x = x or 0
    self.y = y or 0

    -- Sprite size
    self.png = nil
    self.width = 0
    self.height = 0
    self.offset_x = 0
    self.offset_y = 0

    -- Hitbox size/offset. ეს ცალკეა sprite-ისგან, რომ შეჯახება უფრო ზუსტი იყოს.
    self.hitbox_width = 0
    self.hitbox_height = 0
    self.hitbox_offset_x = 0
    self.hitbox_offset_y = 0

    if png_path ~= nil then
        self.png = love.graphics.newImage(png_path)
        self.width = self.png:getWidth()
        self.height = self.png:getHeight()
        self.offset_x = self.width / 2
        self.offset_y = self.height / 2

        -- default: თუ ცალკე არ დავაყენეთ, hitbox = sprite-ის ზომა
        self.hitbox_width = self.width
        self.hitbox_height = self.height
    end

    return self
end

-- ცალკე ფუნქცია hitbox-ის დასაყენებლად
-- ox/oy არის hitbox-ის გადანაცვლება ობიექტის ცენტრიდან.
function BaseObject:setHitbox(width, height, ox, oy)
    self.hitbox_width = width
    self.hitbox_height = height
    self.hitbox_offset_x = ox or 0
    self.hitbox_offset_y = oy or 0
end

function BaseObject:getHitbox()
    local w = self.hitbox_width > 0 and self.hitbox_width or self.width
    local h = self.hitbox_height > 0 and self.hitbox_height or self.height
    local cx = self.x + (self.hitbox_offset_x or 0)
    local cy = self.y + (self.hitbox_offset_y or 0)

    return {
        left = cx - w / 2,
        right = cx + w / 2,
        top = cy - h / 2,
        bottom = cy + h / 2,
        width = w,
        height = h
    }
end

function BaseObject:drawHitbox()
    local hb = self:getHitbox()
    local r, g, b, a = love.graphics.getColor()
    love.graphics.setColor(1, 0, 0, 0.35)
    love.graphics.rectangle("fill", hb.left, hb.top, hb.width, hb.height)
    love.graphics.setColor(r, g, b, a)
end

function BaseObject:draw()
    if self.png ~= nil then
        love.graphics.draw(self.png, self.x, self.y, 0, 1, 1, self.offset_x, self.offset_y)
    end

    -- Debug hitbox visualization
    -- self:drawHitbox()
end

function BaseObject:checkRectangleCollision(other)
    local a = self:getHitbox()
    local b = other:getHitbox()

    return a.right > b.left and
           a.left < b.right and
           a.bottom > b.top and
           a.top < b.bottom
end

return BaseObject
