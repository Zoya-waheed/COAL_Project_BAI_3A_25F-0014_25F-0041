; Module 6: camera and scrolling 
; Updates the camera position when Mario moves
; Keeps Mario within the camera and level boundaries

UpdateCamera:
    push ax
    ; Find Mario's position relative to camera
    mov ax, [hero_x]
    sub ax, [camera_x]
    ; Check if Mario has moved beyond follow position
    cmp ax, CAM_FOLLOW
    jle UpdateCamera_Wall
    ; Calculate new camera position
    mov ax, [hero_x]
    sub ax, CAM_FOLLOW
    ; Make sure camera does not go beyond its maximum
    cmp ax, CAM_MAX
    jle UpdateCamera_NotMax
    mov ax, CAM_MAX

UpdateCamera_NotMax:
    ; Do not allow the camera to move backwards
    cmp ax, [camera_x]
    jle UpdateCamera_Wall
    mov [camera_x], ax

UpdateCamera_Wall:
    ; Check if Mario has moved behind camera
    mov ax, [hero_x]
    cmp ax, [camera_x]
    jge UpdateCamera_RightEnd
    ; Keep Mario at camera's left boundary
    mov ax, [camera_x]
    mov [hero_x], ax
    mov word [hero_xf], 0
    mov word [hero_vx], 0

UpdateCamera_RightEnd:
    ; Check if Mario has reached right end of level
    cmp word [hero_x], LEVEL_PX-16
    jle UpdateCamera_Done
    ; Stop Mario at right boundary
    mov word [hero_x], LEVEL_PX-16
    mov word [hero_vx], 0

UpdateCamera_Done:
    pop ax
    ret