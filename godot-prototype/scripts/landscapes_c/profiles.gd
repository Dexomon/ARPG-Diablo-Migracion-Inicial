extends RefCounted
## Public geography only. No quest, secret, combat or economy data.
## Profile columns are path, landmark, secondary, verge, finish and weather.
## Finishes are earth, paving, boardwalk, ceremonial stone, quarry sleepers and oath mosaics.
const DISTRICTS := {
	"f0":[0,"waystone","stile","rush","loam","pollen"],
	"c0":[1,"niche","sarcophagus","chips","ivy","dust"],
	"h0":[1,"croft","well","meadow","pasture","pollen"],
	"l0":[3,"archway","brazier","tablets","royal","ember"],
	"r0":[2,"pier","sedge","lilies","marsh","wisp"],
	"m0":[4,"crane","seam","chips","shale","mist"],
	"s0":[5,"oath","lectern","tablets","crypt","dust"],
	"f1":[0,"stile","brazier","straw","ochre","sand"],
	"c1":[0,"archway","seam","chips","ochre","sand"],
	"h1":[1,"dome","well","straw","oasis","sand"],
	"l1":[3,"archway","sarcophagus","chips","ochre","ember"],
	"r1":[1,"archway","well","straw","oasis","sand"],
	"m1":[4,"crane","seam","chips","ochre","dust"],
	"s1":[3,"oath","lectern","chips","oasis","dust"],
	"f2":[0,"stile","lodge","rime","sleet","snow"],
	"c2":[0,"seam","oath","rime","ice","mist"],
	"h2":[1,"lodge","brazier","rime","sleet","snow"],
	"l2":[3,"archway","seam","rime","ice","snow"],
	"r2":[2,"pier","brazier","rime","sleet","snow"],
	"m2":[4,"crane","brazier","chips","ice","ember"],
	"s2":[3,"orrery","lectern","rime","ice","dust"],
	"f3":[1,"belfry","brazier","chips","cinder","ember"],
	"c3":[2,"pier","archway","chips","cistern","wisp"],
	"h3":[1,"croft","belfry","chips","cinder","dust"],
	"l3":[3,"archway","belfry","chips","cinder","ember"],
	"r3":[3,"oath","lectern","chips","cistern","dust"],
	"m3":[4,"crane","brazier","chips","cinder","ember"],
	"s3":[3,"niche","sarcophagus","chips","cistern","mist"],
	"f4":[0,"orrery","seam","shards","rift","wisp"],
	"c4":[1,"oath","sarcophagus","shards","night","mist"],
	"h4":[3,"archway","oath","shards","rift","wisp"],
	"l4":[3,"orrery","brazier","shards","night","ember"],
	"r4":[1,"seam","orrery","shards","rift","mist"],
	"m4":[4,"crane","seam","shards","night","wisp"],
	"s4":[3,"oath","orrery","shards","night","dust"],
	"hub/act-1":[3,"dome","well","straw","oasis","sand"],
	"hub/act-2":[1,"lodge","brazier","rime","sleet","snow"],
	"hub/act-3":[3,"belfry","archway","chips","cinder","ember"],
	"hub/act-4":[3,"orrery","oath","shards","night","wisp"]
}
## Shade, sunlit patches, path, wall, inlay, moisture.
const FINISH := {
	"loam":["324532","72824c","9a7850","475746","ccaa6f",0.24],
	"ivy":["283934","546752","736e5d","504e47","a3c481",0.66],
	"pasture":["475e3a","928451","a19177","766250","ecd599",0.0],
	"royal":["363739","666058","887561","686153","e2b856",0.0],
	"marsh":["1a383b","45654a","8c6443","394d45","ffc678",1.0],
	"shale":["424651","727471","917558","645e61","93d7d3",0.5],
	"crypt":["222733","424759","625b61","434454","bda985",0.18],
	"ochre":["785038","b98a52","c89562","8a5843","f2cb84",0.0],
	"oasis":["6f5140","ba935c","ae825d","946646","79dad4",0.06],
	"sleet":["546978","a8bec4","748898","78929e","dcedfc",0.18],
	"ice":["283f55","69919f","7b9398","447181","a8e2f9",0.66],
	"cinder":["413940","63524e","806c66","5c5463","e7a352",0.0],
	"cistern":["292e3b","434c52","715c4d","474556","afbee2",0.65],
	"rift":["382638","683839","985344","543948","ff9763",0.22],
	"night":["2c233b","544363","735777","4a3857","e5aeff",0.41]
}
## Light, horizontal wind, vertical drift and streak size in metres.
const WEATHER := {
	"pollen":["f3dd83",0.63,0.12,0.08],
	"dust":["e2d7c0",0.18,-0.08,0.058],
	"ember":["ff9952",0.29,0.73,0.106],
	"wisp":["a6ffe2",0.23,0.19,0.14],
	"mist":["bee1ef",0.75,-0.15,0.071],
	"sand":["ffdb8b",1.71,-0.24,0.074],
	"snow":["e9fbff",0.67,-1.23,0.095]
}
