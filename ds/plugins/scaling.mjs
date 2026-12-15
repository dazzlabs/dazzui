// Only stored lengths participate. Aliases read the scaled source. Corners
// follow user scaling, while native system sizing leaves them alone.
export function scalingRole(id, type) {
  if (/^radius\.|\.radius$/.test(id)) {
    return id === 'radius.full' ? null : 'corner'
  }
  if (
    ['dimension', 'spacing', 'fontSize', 'lineHeight'].includes(type) &&
    !/^(stroke\.|focus\.)|\.thickness$|\.edge-width$|^spacing\.px$/.test(id)
  )
    return 'length'
  return null
}
