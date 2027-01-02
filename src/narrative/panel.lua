-- Still pictures and short sprite-sheet clips share the same source crop.
local Panel={}

function Panel.load(spec,cache)
    local path,x,y,w,h=unpack(spec)
    local g=love.graphics
    if not cache[path] then
        cache[path]=g.newImage(path)
        cache[path]:setFilter("linear","linear")
    end
    local image=cache[path]
    local count=spec.frames or 1
    local columns=spec.columns or count
    local fps=spec.fps or 1
    assert(count>=1 and count%1==0 and columns>=1 and columns%1==0
        and fps>0 and fps<math.huge,"Invalid animation timing or grid in "..path)
    assert(x>=0 and y>=0 and w>0 and h>0,"Invalid art crop in "..path)
    local panel={image=image,w=w,h=h,fps=fps,quads={}}
    for i=0,count-1 do
        local left=x+(i%columns)*w
        local top=y+math.floor(i/columns)*h
        assert(left+w<=image:getWidth() and top+h<=image:getHeight(),
            "Invalid art crop in "..path)
        panel.quads[i+1]=g.newQuad(left,top,w,h,image:getDimensions())
    end
    return panel
end

function Panel.frame(panel,elapsed)
    -- Play once, then keep the final pose until the reader advances.
    return math.min(#panel.quads,math.floor(elapsed*panel.fps)+1)
end

function Panel.draw(panel,x,y,w,h,elapsed)
    if not panel then return end
    local g=love.graphics
    local scale=math.min(w/panel.w,h/panel.h)
    g.setColor(1,1,1)
    g.draw(panel.image,panel.quads[Panel.frame(panel,elapsed or 0)],
        x+(w-panel.w*scale)/2,y+(h-panel.h*scale)/2,0,scale,scale)
end

return Panel
