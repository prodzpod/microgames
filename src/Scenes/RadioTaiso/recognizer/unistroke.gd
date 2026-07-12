# adapted from from by Todor Imreorov written for godot3 https://github.com/blurymind/1dollar_gesture_recogniser/tree/master 
# available under the MIT License 

var name
var points
var vector
var radians
var Infinity = 88888888888888

func _init(m_name, m_points):
	name = m_name
	points = Resample(m_points, 256)
	radians = IndicativeAngle(points)
	#points = RotateBy(points, -radians)
	points = ScaleTo(points, 250.0)
	points = TranslateTo(points, Vector2(0,0))
	vector = Vectorize(points)

func Resample(pp, n):
	var I = PathLength(pp)/(n - 1) # interval length
	var D = 0.0
	var newpp = [pp[0]]
	#for i in range(points.size()):
	var i = 1
	while (i < pp.size()):
		#var d = Distance(pp[i - 1], pp[i])
		var d = pp[i-1].distance_to(pp[i])
		if ((D + d) >= I):
			var qx = pp[i - 1].x + ((I - D) / d) * (pp[i].x - pp[i - 1].x)
			var qy = pp[i - 1].y + ((I - D) / d) * (pp[i].y - pp[i - 1].y)
			var q = Vector2(qx, qy)
			newpp.append(q)
			#newpp[newpp.size()] = q # append new point 'q'
			pp.insert(i, q) # insert 'q' at position i in points s.t. 'q' will be the next i
			D = 0.0
		else: D += d
		i += 1
	if (newpp.size() == n - 1): # somtimes we fall a rounding-error short of adding the last point, so add it if so
		newpp.append(pp[pp.size() - 1])
	return newpp

func IndicativeAngle(pp):
	var c = Centroid(pp)
	return atan2(c.y - pp[0].y, c.x - pp[0].x)

func RotateBy(pp, rr): # rotates points around centroid
	var c = Centroid(pp)
	var mcos = cos(rr)
	var msin = sin(rr)
	var newpp = PackedVector2Array()
	for i in range(pp.size()):
		var qx = (pp[i].x - c.x) * mcos - (pp[i].x - c.x) * msin + c.x
		var qy = (pp[i].x - c.x) * msin + (pp[i].x - c.x) * mcos + c.x
		newpp.append(Vector2(qx, qy))
	return newpp

func ScaleTo(pp, size): # non-uniform scale; assumes 2D gestures (i.e., no lines)
	var B = BoundingBox(pp)
	var newpp = PackedVector2Array()
	for i in range(pp.size()):	
		var qx = pp[i].x * (size / B.width)
		var qy = pp[i].y * (size / B.height)
		newpp.append(Vector2(qx, qy))
	return newpp

func TranslateTo(pp, pt): # translates pp' centroid
	var c = Centroid(pp)
	var newpp = PackedVector2Array()
	for i in range(pp.size()):
		var qx = pp[i].x + pt.x - c.x
		var qy = pp[i].y + pt.y - c.y
		newpp.append(Vector2(qx, qy))
	return newpp

func Vectorize(pp): # for Protractor
	var sum = 0.0
	var vv = []
	for i in range(pp.size()):
		vv.append(pp[i].x)
		vv.append(pp[i].y)
		sum += pp[i].x * pp[i].x + pp[i].y * pp[i].y
	var magnitude = sqrt(sum)
	for i in range(vv.size()):
		vv[i] /= magnitude
	return vv

func OptimalCosineDistance(v1, v2): # for Protractor
	var a = 0.0;
	var b = 0.0;
	for i in range(0,v1.size(),2):
		a += v1[i] * v2[i] + v1[i + 1] * v2[i + 1]
		b += v1[i] * v2[i + 1] - v1[i + 1] * v2[i]
	var angle = atan(b / a)
	return acos(a * cos(angle) + b * sin(angle))

func Centroid(pp):
	var x = 0.0
	var y = 0.0
	for i in range(pp.size()):
		x += pp[i].x
		y += pp[i].y
	x /= pp.size()
	y /= pp.size()
	return Vector2(x, y)

func BoundingBox(pp):
	var minX = Infinity
	var maxX = -Infinity
	var minY = Infinity
	var maxY = -Infinity
	for i in range(pp.size()):
		minX = min(minX, pp[i].x)
		minY = min(minY, pp[i].y)
		maxX = max(maxX, pp[i].x)
		maxY = max(maxY, pp[i].y)
	return preload("rectangle.gd").new(minX, minY, maxX - minX, maxY - minY)

func PathDistance(pts1, pts2):
	var d = 0.0
	#pts2.resize(pts1.size())
	for i in range(pts1.size()): # assumes pts1.length == pts2.length
		#d += Distance(pts1[i], pts2[i])
		d += pts1[i].distance_to(pts2[i])
	return d / pts1.size()
		   
func PathLength(pp):        
	var d = 0.0 
	#for i in range(pp.size()): 
	var i = 1
	var pp_size = pp.size()
	while (i < pp_size):
		#d += Distance(pp[i - 1], pp[i])
		d += pp[i - 1].distance_to(pp[i])
		i += 1
	return d 
		   
func Distance(p1, p2):
	var dx = p2.x - p1.x
	var dy = p2.y - p1.y
	return sqrt(dx * dx + dy * dy)
