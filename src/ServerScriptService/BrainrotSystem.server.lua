-- BrainrotSystem.server.lua
-- Types, Rarity, Walking/Running AI, BillboardGuis, Tool-Based Catching, Effects

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MAX_BRAINROTS = 40
local CATCH_ZONE_RADIUS = 150

local BrainrotsFolder = Workspace:FindFirstChild("ActiveBrainrots")
if not BrainrotsFolder then
	BrainrotsFolder = Instance.new("Folder")
	BrainrotsFolder.Name = "ActiveBrainrots"
	BrainrotsFolder.Parent = Workspace
end

local Config = require(ReplicatedStorage:WaitForChild("GameConfig"))

-- ============================================
-- ASSET DATABASE (entries with REAL textures)
-- ============================================
local brainrotAssets = {
	{Name = "LaserDown",     MeshId = "rbxassetid://14884214647",     TextureID = "rbxassetid://14884214739"},
	{Name = "leftmesh4",     MeshId = "rbxassetid://14972373862",     TextureID = "rbxassetid://14972374196"},
	{Name = "DynamicHead",   MeshId = "rbxassetid://7672942160",      TextureID = "rbxassetid://7657196146"},
	{Name = "Handle",        MeshId = "rbxassetid://4092899858",      TextureID = "rbxassetid://4095670477"},
	{Name = "scientist",     MeshId = "rbxassetid://14991288836",     TextureID = "rbxassetid://15049630210"},
	{Name = "Object35",      MeshId = "rbxassetid://16402474636",     TextureID = "rbxassetid://16402605207"},
	{Name = "TV",            MeshId = "rbxassetid://13822717130",     TextureID = "rbxassetid://13801137962"},
	{Name = "Spider1",       MeshId = "rbxassetid://4873208747",      TextureID = "rbxassetid://4873149723"},
	{Name = "Cube",          MeshId = "rbxassetid://128787968723307", TextureID = "rbxassetid://99621377159313"},
	{Name = "trippitroppi",  MeshId = "rbxassetid://92983493042296",  TextureID = "rbxassetid://123181229238667"},
	{Name = "Borbardillo",   MeshId = "rbxassetid://134898165797925", TextureID = "rbxassetid://76188612582285"},
	{Name = "Tralalelo",     MeshId = "rbxassetid://93112902198457",  TextureID = "rbxassetid://93700426357888"},
	{Name = "Circle001",     MeshId = "rbxassetid://125113017477684", TextureID = "rbxassetid://115477776657934"},
	{Name = "Cube010",       MeshId = "rbxassetid://133290460944865", TextureID = "rbxassetid://76481043396581"},
	{Name = "Cube012",       MeshId = "rbxassetid://89669946437234",  TextureID = "rbxassetid://102193368456602"},
	{Name = "Cube001",       MeshId = "rbxassetid://132557376058255", TextureID = "rbxassetid://140163581335225"},
    {Name = "Sphere018", MeshId = "rbxassetid://110824241045718", TextureID = "rbxassetid://"},
    {Name = "f", MeshId = "rbxassetid://82710775286040", TextureID = "rbxassetid://"},
    {Name = "Sphere016", MeshId = "rbxassetid://92101699017478", TextureID = "rbxassetid://"},
    {Name = "Sphere015", MeshId = "rbxassetid://86950582249439", TextureID = "rbxassetid://"},
    {Name = "Sphere014", MeshId = "rbxassetid://100627392250625", TextureID = "rbxassetid://"},
    {Name = "Sphere013", MeshId = "rbxassetid://92415275555147", TextureID = "rbxassetid://"},
    {Name = "Sphere012", MeshId = "rbxassetid://124782807923995", TextureID = "rbxassetid://"},
    {Name = "Sphere011", MeshId = "rbxassetid://134663184153600", TextureID = "rbxassetid://"},
    {Name = "Sphere010", MeshId = "rbxassetid://129838664089506", TextureID = "rbxassetid://"},
    {Name = "Sphere009", MeshId = "rbxassetid://135800344418459", TextureID = "rbxassetid://"},
    {Name = "Sphere008", MeshId = "rbxassetid://114529112592373", TextureID = "rbxassetid://"},
    {Name = "Sphere007", MeshId = "rbxassetid://85915222659813", TextureID = "rbxassetid://"},
    {Name = "Sphere006", MeshId = "rbxassetid://95497892584796", TextureID = "rbxassetid://"},
    {Name = "Sphere005", MeshId = "rbxassetid://131842033694891", TextureID = "rbxassetid://"},
    {Name = "Sphere003", MeshId = "rbxassetid://104135755780024", TextureID = "rbxassetid://"},
    {Name = "Sphere002", MeshId = "rbxassetid://112001629309083", TextureID = "rbxassetid://"},
    {Name = "Sphere021", MeshId = "rbxassetid://94385814182977", TextureID = "rbxassetid://"},
    {Name = "Sphere019", MeshId = "rbxassetid://72589018254827", TextureID = "rbxassetid://"},
    {Name = "Sphere020", MeshId = "rbxassetid://125945465928122", TextureID = "rbxassetid://"},
    {Name = "trippitroppi00415", MeshId = "rbxassetid://93103552788157", TextureID = "rbxassetid://"},
    {Name = "trippitroppi00416", MeshId = "rbxassetid://134371120151255", TextureID = "rbxassetid://"},
    {Name = "trippitroppi00417", MeshId = "rbxassetid://101096757821535", TextureID = "rbxassetid://"},
    {Name = "trippitroppi00418", MeshId = "rbxassetid://139426816514102", TextureID = "rbxassetid://"},
    {Name = "trippitroppi00419", MeshId = "rbxassetid://72958164985701", TextureID = "rbxassetid://"},
    {Name = "trippitroppi0042", MeshId = "rbxassetid://85811046880787", TextureID = "rbxassetid://"},
    {Name = "trippitroppi00420", MeshId = "rbxassetid://135970870061486", TextureID = "rbxassetid://"},
    {Name = "trippitroppi00421", MeshId = "rbxassetid://121326046892035", TextureID = "rbxassetid://"},
    {Name = "trippitroppi00422", MeshId = "rbxassetid://83349126657212", TextureID = "rbxassetid://"},
    {Name = "trippitroppi00423", MeshId = "rbxassetid://128611850262865", TextureID = "rbxassetid://"},
    {Name = "trippitroppi00424", MeshId = "rbxassetid://86804222829304", TextureID = "rbxassetid://"},
    {Name = "trippitroppi00425", MeshId = "rbxassetid://107092150232743", TextureID = "rbxassetid://"},
    {Name = "trippitroppi00426", MeshId = "rbxassetid://83497526336219", TextureID = "rbxassetid://"},
    {Name = "trippitroppi0043", MeshId = "rbxassetid://96019204998147", TextureID = "rbxassetid://"},
    {Name = "trippitroppi0044", MeshId = "rbxassetid://105697216222889", TextureID = "rbxassetid://"},
    {Name = "trippitroppi0045", MeshId = "rbxassetid://135177013846952", TextureID = "rbxassetid://"},
    {Name = "trippitroppi0046", MeshId = "rbxassetid://81026730019493", TextureID = "rbxassetid://"},
    {Name = "trippitroppi0047", MeshId = "rbxassetid://90674178809539", TextureID = "rbxassetid://"},
    {Name = "trippitroppi0048", MeshId = "rbxassetid://127098463522010", TextureID = "rbxassetid://"},
    {Name = "trippitroppi0049", MeshId = "rbxassetid://88330623562907", TextureID = "rbxassetid://"},
    {Name = "trippitroppi001", MeshId = "rbxassetid://126959059193819", TextureID = "rbxassetid://"},
    {Name = "trippitroppi00412", MeshId = "rbxassetid://72362950654093", TextureID = "rbxassetid://"},
    {Name = "trippitroppi00411", MeshId = "rbxassetid://81451195800095", TextureID = "rbxassetid://"},
    {Name = "trippitroppi0041", MeshId = "rbxassetid://92558690878638", TextureID = "rbxassetid://"},
    {Name = "trippitroppi00413", MeshId = "rbxassetid://88513534834703", TextureID = "rbxassetid://"},
    {Name = "trippitroppi00410", MeshId = "rbxassetid://113139272591798", TextureID = "rbxassetid://"},
    {Name = "trippitroppi00414", MeshId = "rbxassetid://126681784228423", TextureID = "rbxassetid://"},
    {Name = "Cube3", MeshId = "rbxassetid://138772995595852", TextureID = "rbxassetid://"},
    {Name = "Cube4", MeshId = "rbxassetid://98277681107947", TextureID = "rbxassetid://"},
    {Name = "Cube9", MeshId = "rbxassetid://92052928476647", TextureID = "rbxassetid://"},
    {Name = "Cube2", MeshId = "rbxassetid://111166154091684", TextureID = "rbxassetid://"},
    {Name = "Cube8", MeshId = "rbxassetid://91454058990418", TextureID = "rbxassetid://"},
    {Name = "Cube6", MeshId = "rbxassetid://138668991772069", TextureID = "rbxassetid://"},
    {Name = "Cube5", MeshId = "rbxassetid://118539223921426", TextureID = "rbxassetid://"},
    {Name = "Cube1", MeshId = "rbxassetid://115681210986480", TextureID = "rbxassetid://"},
    {Name = "Cube7", MeshId = "rbxassetid://140313422246624", TextureID = "rbxassetid://"},
    {Name = "Cube001", MeshId = "rbxassetid://90443721741452", TextureID = "rbxassetid://"},
    {Name = "Cube002", MeshId = "rbxassetid://140278168552653", TextureID = "rbxassetid://"},
    {Name = "Cube004", MeshId = "rbxassetid://117167874432952", TextureID = "rbxassetid://"},
    {Name = "Cube010", MeshId = "rbxassetid://120541836784840", TextureID = "rbxassetid://"},
    {Name = "Cube013", MeshId = "rbxassetid://137903977420061", TextureID = "rbxassetid://"},
    {Name = "Cube014", MeshId = "rbxassetid://135193051990523", TextureID = "rbxassetid://"},
    {Name = "Cube015", MeshId = "rbxassetid://130755065837665", TextureID = "rbxassetid://"},
    {Name = "Cube016", MeshId = "rbxassetid://119172972329610", TextureID = "rbxassetid://"},
    {Name = "Cube017", MeshId = "rbxassetid://139732016523159", TextureID = "rbxassetid://"},
    {Name = "Cube022", MeshId = "rbxassetid://78088873997239", TextureID = "rbxassetid://"},
    {Name = "Cube023", MeshId = "rbxassetid://75659425526652", TextureID = "rbxassetid://"},
    {Name = "Cube025", MeshId = "rbxassetid://87998398604482", TextureID = "rbxassetid://"},
    {Name = "Cube027", MeshId = "rbxassetid://75877302949059", TextureID = "rbxassetid://"},
    {Name = "Cube028", MeshId = "rbxassetid://122962944731424", TextureID = "rbxassetid://"},
    {Name = "Cube029", MeshId = "rbxassetid://103838586950163", TextureID = "rbxassetid://"},
    {Name = "Cylinder001", MeshId = "rbxassetid://80036278382408", TextureID = "rbxassetid://"},
    {Name = "surface", MeshId = "rbxassetid://129167080184740", TextureID = "rbxassetid://"},
    {Name = "Cylinder004", MeshId = "rbxassetid://109283214227040", TextureID = "rbxassetid://"},
    {Name = "Cylinder005", MeshId = "rbxassetid://88540950967715", TextureID = "rbxassetid://"},
    {Name = "Torus", MeshId = "rbxassetid://122878410344012", TextureID = "rbxassetid://"},
    {Name = "Tralalelo Tralala0023", MeshId = "rbxassetid://120224098074193", TextureID = "rbxassetid://"},
    {Name = "Tralalelo Tralala0027", MeshId = "rbxassetid://104619115000421", TextureID = "rbxassetid://"},
    {Name = "Tralalelo Tralala0021", MeshId = "rbxassetid://123740489256576", TextureID = "rbxassetid://"},
    {Name = "Tralalelo Tralala0028", MeshId = "rbxassetid://131062643975799", TextureID = "rbxassetid://"},
    {Name = "Tralalelo Tralala00211", MeshId = "rbxassetid://139880733811105", TextureID = "rbxassetid://"},
    {Name = "Tralalelo Tralala0024", MeshId = "rbxassetid://139093654321305", TextureID = "rbxassetid://"},
    {Name = "Tralalelo Tralala00212", MeshId = "rbxassetid://101842840611186", TextureID = "rbxassetid://"},
    {Name = "Tralalelo Tralala0025", MeshId = "rbxassetid://70931261771010", TextureID = "rbxassetid://"},
    {Name = "Tralalelo Tralala00210", MeshId = "rbxassetid://84715310548078", TextureID = "rbxassetid://"},
    {Name = "Tralalelo Tralala0026", MeshId = "rbxassetid://100352684347792", TextureID = "rbxassetid://"},
    {Name = "Tralalelo Tralala0029", MeshId = "rbxassetid://104287532446028", TextureID = "rbxassetid://"},
    {Name = "Tralalelo Tralala0022", MeshId = "rbxassetid://104253889359616", TextureID = "rbxassetid://"},
    {Name = "Tralalelo Tralala001", MeshId = "rbxassetid://79662431128591", TextureID = "rbxassetid://"},
    {Name = "Torus001", MeshId = "rbxassetid://109816501201032", TextureID = "rbxassetid://"},
    {Name = "Cube004", MeshId = "rbxassetid://128928344919704", TextureID = "rbxassetid://"},
    {Name = "Cube012", MeshId = "rbxassetid://99284238581819", TextureID = "rbxassetid://"},
    {Name = "Cube011", MeshId = "rbxassetid://79281062458902", TextureID = "rbxassetid://"},
    {Name = "Cube010", MeshId = "rbxassetid://129970526587758", TextureID = "rbxassetid://"},
    {Name = "Cube009", MeshId = "rbxassetid://79947495540618", TextureID = "rbxassetid://"},
    {Name = "Cube005", MeshId = "rbxassetid://139412003021721", TextureID = "rbxassetid://"},
    {Name = "Cube008", MeshId = "rbxassetid://87435789458053", TextureID = "rbxassetid://"},
    {Name = "Cube003", MeshId = "rbxassetid://76367052401668", TextureID = "rbxassetid://"},
    {Name = "Torus002", MeshId = "rbxassetid://76069436646853", TextureID = "rbxassetid://"},
    {Name = "Sphere", MeshId = "rbxassetid://91125111399439", TextureID = "rbxassetid://"},
    {Name = "Cube002", MeshId = "rbxassetid://98990385605459", TextureID = "rbxassetid://"},
    {Name = "Cube003", MeshId = "rbxassetid://94215210536901", TextureID = "rbxassetid://"},
    {Name = "Cube004", MeshId = "rbxassetid://77845664803747", TextureID = "rbxassetid://"},
    {Name = "Text002", MeshId = "rbxassetid://88283769338365", TextureID = "rbxassetid://"},
    {Name = "Text005", MeshId = "rbxassetid://78339364687642", TextureID = "rbxassetid://"},
    {Name = "Sphere011", MeshId = "rbxassetid://72432356478809", TextureID = "rbxassetid://"},
    {Name = "Sphere010", MeshId = "rbxassetid://112601327067588", TextureID = "rbxassetid://"},
    {Name = "Sphere008", MeshId = "rbxassetid://137173253143846", TextureID = "rbxassetid://"},
    {Name = "Sphere005", MeshId = "rbxassetid://107439228400707", TextureID = "rbxassetid://"},
    {Name = "Sphere004", MeshId = "rbxassetid://127869780983240", TextureID = "rbxassetid://"},
    {Name = "Sphere003", MeshId = "rbxassetid://101120255353945", TextureID = "rbxassetid://"},
    {Name = "Sphere002", MeshId = "rbxassetid://109092939868575", TextureID = "rbxassetid://"},
    {Name = "Cube011", MeshId = "rbxassetid://135197527077453", TextureID = "rbxassetid://"},
    {Name = "Cube013", MeshId = "rbxassetid://137421129501504", TextureID = "rbxassetid://"},
    {Name = "Cube021", MeshId = "rbxassetid://82015955179726", TextureID = "rbxassetid://"},
    {Name = "Cube033", MeshId = "rbxassetid://73669180553743", TextureID = "rbxassetid://"},
    {Name = "Cube052", MeshId = "rbxassetid://128968651000559", TextureID = "rbxassetid://"},
    {Name = "Cube008", MeshId = "rbxassetid://95370404655125", TextureID = "rbxassetid://"},
    {Name = "Cube011", MeshId = "rbxassetid://106750933689674", TextureID = "rbxassetid://"},
    {Name = "Cube013", MeshId = "rbxassetid://115705514560620", TextureID = "rbxassetid://"},
    {Name = "Cube014", MeshId = "rbxassetid://131580467988935", TextureID = "rbxassetid://"},
    {Name = "Cube017", MeshId = "rbxassetid://136679714239375", TextureID = "rbxassetid://"},
    {Name = "Cube018", MeshId = "rbxassetid://134681963106556", TextureID = "rbxassetid://"},
    {Name = "Cube019", MeshId = "rbxassetid://70431541568979", TextureID = "rbxassetid://"},
    {Name = "Cube020", MeshId = "rbxassetid://122460029945270", TextureID = "rbxassetid://"},
    {Name = "Cube021", MeshId = "rbxassetid://138308530277933", TextureID = "rbxassetid://"},
    {Name = "Cube022", MeshId = "rbxassetid://79080933907959", TextureID = "rbxassetid://"},
    {Name = "Cube023", MeshId = "rbxassetid://72930231089832", TextureID = "rbxassetid://"},
    {Name = "Cube025", MeshId = "rbxassetid://97681000552376", TextureID = "rbxassetid://"},
    {Name = "Cube005", MeshId = "rbxassetid://103850264120878", TextureID = "rbxassetid://"},
    {Name = "Cube003", MeshId = "rbxassetid://77051575499594", TextureID = "rbxassetid://"},
    {Name = "Cube006", MeshId = "rbxassetid://130046028821010", TextureID = "rbxassetid://"},
    {Name = "Cube001", MeshId = "rbxassetid://70656558154997", TextureID = "rbxassetid://"},
    {Name = "Cube018", MeshId = "rbxassetid://127259107719696", TextureID = "rbxassetid://"},
    {Name = "Cube028", MeshId = "rbxassetid://133504398820087", TextureID = "rbxassetid://"},
    {Name = "Cube025", MeshId = "rbxassetid://94451418316937", TextureID = "rbxassetid://"},
    {Name = "Cube010", MeshId = "rbxassetid://84306669175276", TextureID = "rbxassetid://"},
    {Name = "Cylinder", MeshId = "rbxassetid://97035885594081", TextureID = "rbxassetid://"},
    {Name = "Cube009", MeshId = "rbxassetid://95896969628409", TextureID = "rbxassetid://"},
    {Name = "Cube005", MeshId = "rbxassetid://95504527518768", TextureID = "rbxassetid://"},
    {Name = "Cube001", MeshId = "rbxassetid://135379726612860", TextureID = "rbxassetid://"},
    {Name = "Cube", MeshId = "rbxassetid://104546804707638", TextureID = "rbxassetid://"},
    {Name = "Plane016", MeshId = "rbxassetid://102113450408072", TextureID = "rbxassetid://"},
    {Name = "Plane015", MeshId = "rbxassetid://108411637823212", TextureID = "rbxassetid://"},
    {Name = "Cube024", MeshId = "rbxassetid://74736250408547", TextureID = "rbxassetid://"},
    {Name = "Cube022", MeshId = "rbxassetid://75517484896304", TextureID = "rbxassetid://"},
    {Name = "Cube021", MeshId = "rbxassetid://127058272149789", TextureID = "rbxassetid://"},
    {Name = "Cube019", MeshId = "rbxassetid://86627254031431", TextureID = "rbxassetid://"},
    {Name = "Cube010", MeshId = "rbxassetid://139048470861791", TextureID = "rbxassetid://"},
    {Name = "Cube001", MeshId = "rbxassetid://101855420602757", TextureID = "rbxassetid://"},
    {Name = "Surface", MeshId = "rbxassetid://110432486149841", TextureID = "rbxassetid://"},
    {Name = "Cube014", MeshId = "rbxassetid://103215707860484", TextureID = "rbxassetid://131283761584644"},
    {Name = "Cube009", MeshId = "rbxassetid://98647578401170", TextureID = "rbxassetid://"},
    {Name = "Cube002", MeshId = "rbxassetid://78036820065424", TextureID = "rbxassetid://"},
    {Name = "Cube", MeshId = "rbxassetid://105828245278497", TextureID = "rbxassetid://"},
    {Name = "Cube003", MeshId = "rbxassetid://99675006601973", TextureID = "rbxassetid://"},
    {Name = "Cube004", MeshId = "rbxassetid://120889367035060", TextureID = "rbxassetid://"},
    {Name = "Cube006", MeshId = "rbxassetid://96026414257799", TextureID = "rbxassetid://"},
    {Name = "Cube022", MeshId = "rbxassetid://88681322999758", TextureID = "rbxassetid://"},
    {Name = "Cube001", MeshId = "rbxassetid://90420816269082", TextureID = "rbxassetid://"},
    {Name = "Cube012", MeshId = "rbxassetid://79882069329124", TextureID = "rbxassetid://"},
    {Name = "Cube007", MeshId = "rbxassetid://123127493932958", TextureID = "rbxassetid://"},
    {Name = "Cube014", MeshId = "rbxassetid://106036841585468", TextureID = "rbxassetid://"},
    {Name = "Cube030", MeshId = "rbxassetid://114883160060542", TextureID = "rbxassetid://"},
    {Name = "Cube012", MeshId = "rbxassetid://129572545669052", TextureID = "rbxassetid://"},
    {Name = "Cube009", MeshId = "rbxassetid://137828839183169", TextureID = "rbxassetid://"},
    {Name = "Cube003", MeshId = "rbxassetid://134916327563777", TextureID = "rbxassetid://"},
    {Name = "Cube002", MeshId = "rbxassetid://132005483117726", TextureID = "rbxassetid://"},
    {Name = "Cube001", MeshId = "rbxassetid://120422926391368", TextureID = "rbxassetid://"},
    {Name = "Cube", MeshId = "rbxassetid://80851430771159", TextureID = "rbxassetid://"},
    {Name = "Sphere", MeshId = "rbxassetid://88136769225467", TextureID = "rbxassetid://"},
    {Name = "Cube007", MeshId = "rbxassetid://100823011172748", TextureID = "rbxassetid://"},
    {Name = "Cube006", MeshId = "rbxassetid://74788777815555", TextureID = "rbxassetid://"},
    {Name = "Cube005", MeshId = "rbxassetid://86493597446960", TextureID = "rbxassetid://"},
    {Name = "Cube002", MeshId = "rbxassetid://102902071420913", TextureID = "rbxassetid://"},
    {Name = "Cube014", MeshId = "rbxassetid://93853932505006", TextureID = "rbxassetid://"},
    {Name = "Cube030", MeshId = "rbxassetid://133635749639574", TextureID = "rbxassetid://"},
    {Name = "Cube027", MeshId = "rbxassetid://78710445846285", TextureID = "rbxassetid://"},
    {Name = "Cube008", MeshId = "rbxassetid://106716083705632", TextureID = "rbxassetid://"},
    {Name = "Cube004", MeshId = "rbxassetid://83025120345939", TextureID = "rbxassetid://"},
    {Name = "Cylinder001", MeshId = "rbxassetid://92581633357190", TextureID = "rbxassetid://"},
    {Name = "Cube002", MeshId = "rbxassetid://80496462949545", TextureID = "rbxassetid://95371346517347"},
    {Name = "Cube003", MeshId = "rbxassetid://132465494294795", TextureID = "rbxassetid://"},
    {Name = "Cube014", MeshId = "rbxassetid://84061675612836", TextureID = "rbxassetid://"},
    {Name = "Cube001", MeshId = "rbxassetid://103073505118503", TextureID = "rbxassetid://"},
    {Name = "Cube009", MeshId = "rbxassetid://88428972214373", TextureID = "rbxassetid://"},
    {Name = "Cube", MeshId = "rbxassetid://91434447528535", TextureID = "rbxassetid://"},
    {Name = "Cylinder", MeshId = "rbxassetid://123942422635340", TextureID = "rbxassetid://"},
    {Name = "Cube009", MeshId = "rbxassetid://121825619873280", TextureID = "rbxassetid://"},
    {Name = "Sphere002", MeshId = "rbxassetid://134322250123214", TextureID = "rbxassetid://"},
    {Name = "Cube011", MeshId = "rbxassetid://85233057078756", TextureID = "rbxassetid://"},
    {Name = "Plane", MeshId = "rbxassetid://93594790022939", TextureID = "rbxassetid://"},
    {Name = "Plane001", MeshId = "rbxassetid://103293982246033", TextureID = "rbxassetid://"},
    {Name = "Plane004", MeshId = "rbxassetid://77237942309612", TextureID = "rbxassetid://"},
    {Name = "Circle", MeshId = "rbxassetid://95153744546754", TextureID = "rbxassetid://"},
    {Name = "Plane003", MeshId = "rbxassetid://126365750532913", TextureID = "rbxassetid://"},
    {Name = "Plane011", MeshId = "rbxassetid://139019181837609", TextureID = "rbxassetid://"},
    {Name = "Plane005", MeshId = "rbxassetid://139791709901709", TextureID = "rbxassetid://"},
    {Name = "Plane003", MeshId = "rbxassetid://137165932616783", TextureID = "rbxassetid://"},
    {Name = "Cube022", MeshId = "rbxassetid://79340710682569", TextureID = "rbxassetid://"},
    {Name = "Cube002", MeshId = "rbxassetid://72884880897795", TextureID = "rbxassetid://"},
    {Name = "Cube001", MeshId = "rbxassetid://115605202474283", TextureID = "rbxassetid://"},
    {Name = "Cube014", MeshId = "rbxassetid://122885577169430", TextureID = "rbxassetid://"},
    {Name = "Cube015", MeshId = "rbxassetid://136449992800839", TextureID = "rbxassetid://"},
    {Name = "Cube008", MeshId = "rbxassetid://127381275574731", TextureID = "rbxassetid://"},
    {Name = "Plane007", MeshId = "rbxassetid://103539904057942", TextureID = "rbxassetid://"},
    {Name = "Circle002", MeshId = "rbxassetid://74994722283146", TextureID = "rbxassetid://"},
    {Name = "Circle011", MeshId = "rbxassetid://131813535264708", TextureID = "rbxassetid://"},
    {Name = "Circle013", MeshId = "rbxassetid://131353908954372", TextureID = "rbxassetid://"},
    {Name = "Cube011", MeshId = "rbxassetid://79468756071894", TextureID = "rbxassetid://"},
    {Name = "Cube012", MeshId = "rbxassetid://78762891861320", TextureID = "rbxassetid://"},
    {Name = "Cube015", MeshId = "rbxassetid://86140313594550", TextureID = "rbxassetid://"},
    {Name = "Cube016", MeshId = "rbxassetid://121364574057170", TextureID = "rbxassetid://"},
    {Name = "Cube017", MeshId = "rbxassetid://135076972161122", TextureID = "rbxassetid://"},
    {Name = "Cube018", MeshId = "rbxassetid://105734943102358", TextureID = "rbxassetid://"},
    {Name = "Cube019", MeshId = "rbxassetid://77169298578551", TextureID = "rbxassetid://"},
    {Name = "Cube022", MeshId = "rbxassetid://108290366039385", TextureID = "rbxassetid://"},
    {Name = "Plane001", MeshId = "rbxassetid://133422050919076", TextureID = "rbxassetid://"},
    {Name = "Plane005", MeshId = "rbxassetid://111440994165179", TextureID = "rbxassetid://"},
    {Name = "Plane006", MeshId = "rbxassetid://102468011755794", TextureID = "rbxassetid://"},
    {Name = "BzierCurve004", MeshId = "rbxassetid://79255459423950", TextureID = "rbxassetid://"},
    {Name = "surface", MeshId = "rbxassetid://129542852084288", TextureID = "rbxassetid://"},
    {Name = "Cube005", MeshId = "rbxassetid://137478513568295", TextureID = "rbxassetid://"},
    {Name = "Cube020", MeshId = "rbxassetid://80994234931921", TextureID = "rbxassetid://"},
    {Name = "Cube021", MeshId = "rbxassetid://139249325534154", TextureID = "rbxassetid://"},
    {Name = "Cube024", MeshId = "rbxassetid://137542580447037", TextureID = "rbxassetid://"},
    {Name = "Cube025", MeshId = "rbxassetid://93701840004497", TextureID = "rbxassetid://"},
    {Name = "Cube027", MeshId = "rbxassetid://85900612783235", TextureID = "rbxassetid://"},
    {Name = "Cube028", MeshId = "rbxassetid://102667818251608", TextureID = "rbxassetid://"},
    {Name = "Cube030", MeshId = "rbxassetid://91403761044685", TextureID = "rbxassetid://"},
    {Name = "Cube031", MeshId = "rbxassetid://118635827926384", TextureID = "rbxassetid://"},
    {Name = "Cube032", MeshId = "rbxassetid://99270259740012", TextureID = "rbxassetid://"},
    {Name = "Cube059", MeshId = "rbxassetid://134868560696328", TextureID = "rbxassetid://"},
    {Name = "Cube001", MeshId = "rbxassetid://127165613684502", TextureID = "rbxassetid://"},
    {Name = "Cube8", MeshId = "rbxassetid://109674982414654", TextureID = "rbxassetid://"},
    {Name = "Cube4", MeshId = "rbxassetid://110003811717498", TextureID = "rbxassetid://"},
    {Name = "Cube6", MeshId = "rbxassetid://131538217500607", TextureID = "rbxassetid://"},
    {Name = "Cube7", MeshId = "rbxassetid://87625988509938", TextureID = "rbxassetid://"},
    {Name = "Cube3", MeshId = "rbxassetid://126458370469392", TextureID = "rbxassetid://"},
    {Name = "Cube9", MeshId = "rbxassetid://75744331491726", TextureID = "rbxassetid://"},
    {Name = "Cube1", MeshId = "rbxassetid://121544391459866", TextureID = "rbxassetid://"},
    {Name = "Cube2", MeshId = "rbxassetid://107402927858791", TextureID = "rbxassetid://"},
    {Name = "Cube5", MeshId = "rbxassetid://86153990538935", TextureID = "rbxassetid://"},
    {Name = "Cube001", MeshId = "rbxassetid://80759429595447", TextureID = "rbxassetid://"},
    {Name = "Cube005", MeshId = "rbxassetid://88672350700406", TextureID = "rbxassetid://"},
    {Name = "Cube014", MeshId = "rbxassetid://110970458318823", TextureID = "rbxassetid://"},
    {Name = "Cube010", MeshId = "rbxassetid://95096578163385", TextureID = "rbxassetid://"},
    {Name = "Plane003", MeshId = "rbxassetid://75865280719977", TextureID = "rbxassetid://106270891643417"},
    {Name = "Cube007", MeshId = "rbxassetid://75812234211585", TextureID = "rbxassetid://"},
    {Name = "Cube005", MeshId = "rbxassetid://124761853610515", TextureID = "rbxassetid://"},
    {Name = "Cube006", MeshId = "rbxassetid://120441351172328", TextureID = "rbxassetid://"},
    {Name = "Cube002", MeshId = "rbxassetid://137188143538977", TextureID = "rbxassetid://"},
    {Name = "Cube", MeshId = "rbxassetid://123270967041815", TextureID = "rbxassetid://"},
    {Name = "Cube008", MeshId = "rbxassetid://92479574952149", TextureID = "rbxassetid://"},
    {Name = "Sphere002", MeshId = "rbxassetid://100655783158981", TextureID = "rbxassetid://"},
    {Name = "Cube001", MeshId = "rbxassetid://130016435336381", TextureID = "rbxassetid://"},
    {Name = "Cube006", MeshId = "rbxassetid://128886262726457", TextureID = "rbxassetid://"},
    {Name = "Cube003", MeshId = "rbxassetid://125393721990240", TextureID = "rbxassetid://"},
    {Name = "Cube004", MeshId = "rbxassetid://75930249536162", TextureID = "rbxassetid://"},
    {Name = "Cube008", MeshId = "rbxassetid://102276250259621", TextureID = "rbxassetid://"},
    {Name = "Cube010", MeshId = "rbxassetid://82799337207750", TextureID = "rbxassetid://"},
    {Name = "Cube015", MeshId = "rbxassetid://80459110118056", TextureID = "rbxassetid://"},
    {Name = "Cube019", MeshId = "rbxassetid://95197268244961", TextureID = "rbxassetid://"},
    {Name = "Cube020", MeshId = "rbxassetid://82729046947275", TextureID = "rbxassetid://"},
    {Name = "Cube002", MeshId = "rbxassetid://124689212931310", TextureID = "rbxassetid://"},
    {Name = "Part2847", MeshId = "rbxassetid://138045907838271", TextureID = "rbxassetid://"},
    {Name = "Partfbf1", MeshId = "rbxassetid://89457851207813", TextureID = "rbxassetid://"},
    {Name = "Partcee6", MeshId = "rbxassetid://110981560254300", TextureID = "rbxassetid://"},
    {Name = "Part9e37", MeshId = "rbxassetid://127000349708182", TextureID = "rbxassetid://"},
    {Name = "Part2165", MeshId = "rbxassetid://135607736010141", TextureID = "rbxassetid://"},
    {Name = "Partf6ae", MeshId = "rbxassetid://120608711226942", TextureID = "rbxassetid://"},
    {Name = "Part047d", MeshId = "rbxassetid://136413958806478", TextureID = "rbxassetid://"},
    {Name = "Objecteef4", MeshId = "rbxassetid://121465647128962", TextureID = "rbxassetid://"},
    {Name = "Part256b", MeshId = "rbxassetid://138116879436508", TextureID = "rbxassetid://"},
    {Name = "Object138b", MeshId = "rbxassetid://83743899612160", TextureID = "rbxassetid://"},
    {Name = "Objectae0f", MeshId = "rbxassetid://127422414093335", TextureID = "rbxassetid://"},
    {Name = "Objectc06a", MeshId = "rbxassetid://121834492203313", TextureID = "rbxassetid://"},
    {Name = "Objectbe09", MeshId = "rbxassetid://134092551515300", TextureID = "rbxassetid://"},
    {Name = "Parteec5", MeshId = "rbxassetid://123683994338596", TextureID = "rbxassetid://"},
    {Name = "Part6ab6", MeshId = "rbxassetid://76354841584439", TextureID = "rbxassetid://"},
    {Name = "Object2a06", MeshId = "rbxassetid://70605732903289", TextureID = "rbxassetid://"},
    {Name = "Object202d", MeshId = "rbxassetid://138549521797481", TextureID = "rbxassetid://"},
    {Name = "Object748a", MeshId = "rbxassetid://94791065250698", TextureID = "rbxassetid://"},
    {Name = "Part08a2", MeshId = "rbxassetid://102222467621085", TextureID = "rbxassetid://"},
    {Name = "Partaac3", MeshId = "rbxassetid://90295467525687", TextureID = "rbxassetid://"},
    {Name = "Object3ade", MeshId = "rbxassetid://118461169722630", TextureID = "rbxassetid://"},
    {Name = "Objectf178", MeshId = "rbxassetid://121157940658297", TextureID = "rbxassetid://"},
    {Name = "Object70cb", MeshId = "rbxassetid://100752085007848", TextureID = "rbxassetid://"},
    {Name = "Partabba", MeshId = "rbxassetid://72036715311296", TextureID = "rbxassetid://"},
    {Name = "Objectf145", MeshId = "rbxassetid://115904054830745", TextureID = "rbxassetid://"},
    {Name = "Partfe31", MeshId = "rbxassetid://11682601269", TextureID = "rbxassetid://"},
    {Name = "Part2739", MeshId = "rbxassetid://11682600693", TextureID = "rbxassetid://"},
    {Name = "Objectc311", MeshId = "rbxassetid://11682599056", TextureID = "rbxassetid://"},
    {Name = "Object6664", MeshId = "rbxassetid://11682599997", TextureID = "rbxassetid://"},
    {Name = "Partda63", MeshId = "rbxassetid://11682602698", TextureID = "rbxassetid://"},
    {Name = "Objecta950", MeshId = "rbxassetid://11682601961", TextureID = "rbxassetid://"},
    {Name = "Object8d86", MeshId = "rbxassetid://11682597912", TextureID = "rbxassetid://"},
    {Name = "Partbf07", MeshId = "rbxassetid://1185246", TextureID = "rbxassetid://5013397"},
    {Name = "Object8856", MeshId = "rbxassetid://867919101", TextureID = "rbxassetid://"},
    {Name = "Part63c5", MeshId = "rbxassetid://1828182165", TextureID = "rbxassetid://"},
    {Name = "Part0757", MeshId = "rbxassetid://11140453303", TextureID = "rbxassetid://11116724147"},
    {Name = "Object21bc", MeshId = "rbxassetid://32054761", TextureID = "rbxassetid://"},
    {Name = "Partf308", MeshId = "rbxassetid://71115770412913", TextureID = "rbxassetid://"},
    {Name = "Objectc368", MeshId = "rbxassetid://107865075959015", TextureID = "rbxassetid://"},
    {Name = "Partb8fe", MeshId = "rbxassetid://90363418582479", TextureID = "rbxassetid://"},
    {Name = "Object23b9", MeshId = "rbxassetid://101467462028012", TextureID = "rbxassetid://"},
    {Name = "Part411d", MeshId = "rbxassetid://137033830239683", TextureID = "rbxassetid://"},
    {Name = "Objectc8bf", MeshId = "rbxassetid://83648156092049", TextureID = "rbxassetid://"},
    {Name = "Part770c", MeshId = "rbxassetid://111747915220934", TextureID = "rbxassetid://"},
    {Name = "Object0769", MeshId = "rbxassetid://88297863042831", TextureID = "rbxassetid://"},
    {Name = "Object0e11", MeshId = "rbxassetid://115601264850731", TextureID = "rbxassetid://"},
    {Name = "Partb0b8", MeshId = "rbxassetid://92385834812050", TextureID = "rbxassetid://"},
    {Name = "Partb1a4", MeshId = "rbxassetid://137709854180718", TextureID = "rbxassetid://"},
    {Name = "Objecteb1c", MeshId = "rbxassetid://76191469367846", TextureID = "rbxassetid://"},
    {Name = "Part758f", MeshId = "rbxassetid://121735773356544", TextureID = "rbxassetid://"},
    {Name = "Objecte072", MeshId = "rbxassetid://127815607340154", TextureID = "rbxassetid://"},
    {Name = "Objectd104", MeshId = "rbxassetid://75493513582368", TextureID = "rbxassetid://"},
    {Name = "Part28d3", MeshId = "rbxassetid://103961245828838", TextureID = "rbxassetid://"},
    {Name = "Objectfac2", MeshId = "rbxassetid://139345545007312", TextureID = "rbxassetid://"},
    {Name = "Object612e", MeshId = "rbxassetid://89187925728480", TextureID = "rbxassetid://"},
    {Name = "Object2a01", MeshId = "rbxassetid://139683449551600", TextureID = "rbxassetid://"},
    {Name = "Partd736", MeshId = "rbxassetid://139758712218854", TextureID = "rbxassetid://"},
    {Name = "Object1a9b", MeshId = "rbxassetid://136642317494245", TextureID = "rbxassetid://"},
    {Name = "Part7aef", MeshId = "rbxassetid://80343906173640", TextureID = "rbxassetid://"},
    {Name = "Objectecf3", MeshId = "rbxassetid://120938909658226", TextureID = "rbxassetid://"},
    {Name = "Object2351", MeshId = "rbxassetid://77671530384301", TextureID = "rbxassetid://"},
    {Name = "Objectb718", MeshId = "rbxassetid://103413484786692", TextureID = "rbxassetid://"},
    {Name = "Part3d12", MeshId = "rbxassetid://80354465759111", TextureID = "rbxassetid://"},
    {Name = "Part8d24", MeshId = "rbxassetid://118351907327199", TextureID = "rbxassetid://"},
    {Name = "Partf827", MeshId = "rbxassetid://108052390278219", TextureID = "rbxassetid://"},
    {Name = "Partd662", MeshId = "rbxassetid://92911777951327", TextureID = "rbxassetid://"},
    {Name = "Part6a75", MeshId = "rbxassetid://129743142378205", TextureID = "rbxassetid://"},
    {Name = "Partcd1c", MeshId = "rbxassetid://71810630112758", TextureID = "rbxassetid://"},
    {Name = "Object7fd0", MeshId = "rbxassetid://93818407229576", TextureID = "rbxassetid://"},
    {Name = "Object87cd", MeshId = "rbxassetid://78169304777773", TextureID = "rbxassetid://"},
    {Name = "Object659e", MeshId = "rbxassetid://91508331795619", TextureID = "rbxassetid://"},
    {Name = "Objecte6f2", MeshId = "rbxassetid://116762403843201", TextureID = "rbxassetid://"},
    {Name = "Object30a0", MeshId = "rbxassetid://129300965895179", TextureID = "rbxassetid://"},
    {Name = "Part3e22", MeshId = "rbxassetid://92001612851229", TextureID = "rbxassetid://"},
    {Name = "Object5aab", MeshId = "rbxassetid://86170661702697", TextureID = "rbxassetid://"},
    {Name = "Part873e", MeshId = "rbxassetid://89593451635706", TextureID = "rbxassetid://"},
    {Name = "Object7f7f", MeshId = "rbxassetid://117396152085627", TextureID = "rbxassetid://"},
    {Name = "Object1e80", MeshId = "rbxassetid://96304985142865", TextureID = "rbxassetid://"},
    {Name = "Part5d2b", MeshId = "rbxassetid://119280036029193", TextureID = "rbxassetid://"},
    {Name = "Part911c", MeshId = "rbxassetid://123047422735642", TextureID = "rbxassetid://"},
    {Name = "Part5dec", MeshId = "rbxassetid://92799821312329", TextureID = "rbxassetid://"},
    {Name = "Part63b1", MeshId = "rbxassetid://109142170633488", TextureID = "rbxassetid://"},
    {Name = "Object1d80", MeshId = "rbxassetid://83124237710764", TextureID = "rbxassetid://"},
    {Name = "Object29b4", MeshId = "rbxassetid://105264766281209", TextureID = "rbxassetid://"},
    {Name = "Object91d0", MeshId = "rbxassetid://106703187200622", TextureID = "rbxassetid://"},
    {Name = "Objecte65f", MeshId = "rbxassetid://119426344650982", TextureID = "rbxassetid://"},
    {Name = "Objecta299", MeshId = "rbxassetid://101506053699836", TextureID = "rbxassetid://"},
    {Name = "Object85ca", MeshId = "rbxassetid://133745031696799", TextureID = "rbxassetid://"},
    {Name = "Object1add", MeshId = "rbxassetid://88765055367398", TextureID = "rbxassetid://"},
    {Name = "Objectaab3", MeshId = "rbxassetid://89359591045283", TextureID = "rbxassetid://"},
    {Name = "Part74e1", MeshId = "rbxassetid://100196566655029", TextureID = "rbxassetid://"},
    {Name = "Object6fd4", MeshId = "rbxassetid://83713036565343", TextureID = "rbxassetid://"},
    {Name = "Parta722", MeshId = "rbxassetid://87520130316102", TextureID = "rbxassetid://"},
    {Name = "Objectcb60", MeshId = "rbxassetid://84356737975196", TextureID = "rbxassetid://"},
    {Name = "Object3009", MeshId = "rbxassetid://100332630665837", TextureID = "rbxassetid://"},
    {Name = "Partc9a0", MeshId = "rbxassetid://76924075924779", TextureID = "rbxassetid://"},
    {Name = "Objectf584", MeshId = "rbxassetid://101935601864725", TextureID = "rbxassetid://"},
    {Name = "Part8e85", MeshId = "rbxassetid://100094810753529", TextureID = "rbxassetid://"},
    {Name = "Part3327", MeshId = "rbxassetid://110413191398678", TextureID = "rbxassetid://"},
    {Name = "Object651c", MeshId = "rbxassetid://114303580036724", TextureID = "rbxassetid://"},
    {Name = "Object14f6", MeshId = "rbxassetid://117605918915025", TextureID = "rbxassetid://"},
    {Name = "Parteaf2", MeshId = "rbxassetid://125906713997008", TextureID = "rbxassetid://"},
    {Name = "Parta0be", MeshId = "rbxassetid://130760821132219", TextureID = "rbxassetid://"},
    {Name = "Part612d", MeshId = "rbxassetid://120800728687253", TextureID = "rbxassetid://"},
    {Name = "Objectfff0", MeshId = "rbxassetid://84795301379607", TextureID = "rbxassetid://"},
    {Name = "Part777c", MeshId = "rbxassetid://113600252356897", TextureID = "rbxassetid://"},
    {Name = "Part4c8b", MeshId = "rbxassetid://103113371264371", TextureID = "rbxassetid://"},
    {Name = "Object3825", MeshId = "rbxassetid://113686226736653", TextureID = "rbxassetid://"},
    {Name = "Part9c4f", MeshId = "rbxassetid://113021251058194", TextureID = "rbxassetid://"},
    {Name = "Object8f17", MeshId = "rbxassetid://88060477794804", TextureID = "rbxassetid://"},
    {Name = "Objectd860", MeshId = "rbxassetid://137018020194939", TextureID = "rbxassetid://"},
    {Name = "Object245e", MeshId = "rbxassetid://134831614936280", TextureID = "rbxassetid://"},
    {Name = "Object5b5f", MeshId = "rbxassetid://119658121045638", TextureID = "rbxassetid://"},
    {Name = "Part5a6f", MeshId = "rbxassetid://110516481045551", TextureID = "rbxassetid://"},
    {Name = "Object4c6b", MeshId = "rbxassetid://111583492573190", TextureID = "rbxassetid://"},
    {Name = "Object1ea2", MeshId = "rbxassetid://86175265315939", TextureID = "rbxassetid://"},
    {Name = "Objecte25c", MeshId = "rbxassetid://137220070402684", TextureID = "rbxassetid://"},
    {Name = "Part8fa3", MeshId = "rbxassetid://94062632951661", TextureID = "rbxassetid://"},
    {Name = "Part6802", MeshId = "rbxassetid://84218846446581", TextureID = "rbxassetid://"},
    {Name = "Parteb59", MeshId = "rbxassetid://107026074328861", TextureID = "rbxassetid://"},
    {Name = "Object8c08", MeshId = "rbxassetid://93514377391793", TextureID = "rbxassetid://"},
    {Name = "Part5b22", MeshId = "rbxassetid://130505355788330", TextureID = "rbxassetid://"},
    {Name = "Objectba0b", MeshId = "rbxassetid://96055231756184", TextureID = "rbxassetid://"},
    {Name = "Part132e", MeshId = "rbxassetid://85731112191870", TextureID = "rbxassetid://"},
    {Name = "Object2797", MeshId = "rbxassetid://86356680009836", TextureID = "rbxassetid://"},
    {Name = "Object8f32", MeshId = "rbxassetid://134817961320080", TextureID = "rbxassetid://"},
    {Name = "Part63d0", MeshId = "rbxassetid://115748878125130", TextureID = "rbxassetid://"},
    {Name = "Part6f3c", MeshId = "rbxassetid://89193961709089", TextureID = "rbxassetid://"},
    {Name = "Object7f7b", MeshId = "rbxassetid://127340791838959", TextureID = "rbxassetid://"},
    {Name = "Partbdb4", MeshId = "rbxassetid://104541135082250", TextureID = "rbxassetid://"},
    {Name = "Object2574", MeshId = "rbxassetid://107070649462777", TextureID = "rbxassetid://"},
    {Name = "Objectec79", MeshId = "rbxassetid://98064416427276", TextureID = "rbxassetid://"},
    {Name = "Objectdb8a", MeshId = "rbxassetid://120517496546090", TextureID = "rbxassetid://"},
    {Name = "Part8982", MeshId = "rbxassetid://100795515315315", TextureID = "rbxassetid://"},
    {Name = "Object9821", MeshId = "rbxassetid://131411136412738", TextureID = "rbxassetid://"},
    {Name = "Part26ca", MeshId = "rbxassetid://94661458571779", TextureID = "rbxassetid://"},
    {Name = "Object742b", MeshId = "rbxassetid://121130229633837", TextureID = "rbxassetid://"},
    {Name = "Partbfde", MeshId = "rbxassetid://85708297436645", TextureID = "rbxassetid://"},
    {Name = "Object89a8", MeshId = "rbxassetid://124415362632905", TextureID = "rbxassetid://"},
    {Name = "Object6696", MeshId = "rbxassetid://121861758809651", TextureID = "rbxassetid://"},
    {Name = "Object9184", MeshId = "rbxassetid://94778561911921", TextureID = "rbxassetid://"},
    {Name = "Part537d", MeshId = "rbxassetid://104757525524831", TextureID = "rbxassetid://"},
    {Name = "Object41c1", MeshId = "rbxassetid://72470365275214", TextureID = "rbxassetid://"},
    {Name = "Part7a68", MeshId = "rbxassetid://90693538691968", TextureID = "rbxassetid://"},
    {Name = "Partfa84", MeshId = "rbxassetid://99862403877339", TextureID = "rbxassetid://"},
    {Name = "Objectd3bf", MeshId = "rbxassetid://114081529983012", TextureID = "rbxassetid://"},
    {Name = "Partf39a", MeshId = "rbxassetid://108681458663519", TextureID = "rbxassetid://"},
    {Name = "Object489c", MeshId = "rbxassetid://71417904000970", TextureID = "rbxassetid://"},
    {Name = "Objectae3d", MeshId = "rbxassetid://95861068373597", TextureID = "rbxassetid://"},
    {Name = "Part1215", MeshId = "rbxassetid://72849019229130", TextureID = "rbxassetid://"},
    {Name = "Objectada1", MeshId = "rbxassetid://133362179274209", TextureID = "rbxassetid://"},
    {Name = "Object8ae2", MeshId = "rbxassetid://128345088504654", TextureID = "rbxassetid://"},
    {Name = "Part9580", MeshId = "rbxassetid://120672081278056", TextureID = "rbxassetid://"},
    {Name = "Objectaa48", MeshId = "rbxassetid://71797209790539", TextureID = "rbxassetid://"},
    {Name = "Objecte12c", MeshId = "rbxassetid://118613998714460", TextureID = "rbxassetid://"},
    {Name = "Object99bb", MeshId = "rbxassetid://73461365029994", TextureID = "rbxassetid://"},
    {Name = "Partbb04", MeshId = "rbxassetid://107211437841520", TextureID = "rbxassetid://"},
    {Name = "Objectccca", MeshId = "rbxassetid://125327682188868", TextureID = "rbxassetid://"},
    {Name = "Part5477", MeshId = "rbxassetid://93894274616210", TextureID = "rbxassetid://"},
    {Name = "Object217b", MeshId = "rbxassetid://118287635344026", TextureID = "rbxassetid://"},
    {Name = "Object4e2e", MeshId = "rbxassetid://76053061089071", TextureID = "rbxassetid://"},
    {Name = "Objectd8ab", MeshId = "rbxassetid://138478658518356", TextureID = "rbxassetid://"},
    {Name = "Object68c6", MeshId = "rbxassetid://134680464894124", TextureID = "rbxassetid://"},
    {Name = "Objectfaf3", MeshId = "rbxassetid://127677385318724", TextureID = "rbxassetid://"},
    {Name = "Partf9d7", MeshId = "rbxassetid://113550958785098", TextureID = "rbxassetid://"},
    {Name = "Part5556", MeshId = "rbxassetid://124963907384813", TextureID = "rbxassetid://"},
    {Name = "Object4b39", MeshId = "rbxassetid://140011866047206", TextureID = "rbxassetid://91146063203206"},
    {Name = "Part0778", MeshId = "rbxassetid://106146610540757", TextureID = "rbxassetid://"},
    {Name = "Partd140", MeshId = "rbxassetid://122327549901040", TextureID = "rbxassetid://"},
    {Name = "Partf2bd", MeshId = "rbxassetid://82346397420150", TextureID = "rbxassetid://"},
    {Name = "Objectb546", MeshId = "rbxassetid://125113017477684", TextureID = "rbxassetid://115477776657934"},
    {Name = "Object0282", MeshId = "rbxassetid://77669262789294", TextureID = "rbxassetid://"},
    {Name = "Objectd67e", MeshId = "rbxassetid://112514228472682", TextureID = "rbxassetid://"},
    {Name = "Parta074", MeshId = "rbxassetid://115602253030514", TextureID = "rbxassetid://"},
    {Name = "Partbe3c", MeshId = "rbxassetid://120054216992808", TextureID = "rbxassetid://"},
    {Name = "Object02ae", MeshId = "rbxassetid://102271883137995", TextureID = "rbxassetid://"},
    {Name = "Partbba2", MeshId = "rbxassetid://93654167376327", TextureID = "rbxassetid://"},
    {Name = "Part8034", MeshId = "rbxassetid://81304350753620", TextureID = "rbxassetid://"},
    {Name = "Objectbf9e", MeshId = "rbxassetid://110562471795285", TextureID = "rbxassetid://115435298217347"},
    {Name = "Partd587", MeshId = "rbxassetid://74316913515708", TextureID = "rbxassetid://"},
    {Name = "Parte0e7", MeshId = "rbxassetid://95600634168434", TextureID = "rbxassetid://"},
    {Name = "Object2f99", MeshId = "rbxassetid://125192532075983", TextureID = "rbxassetid://"},
    {Name = "Part61e1", MeshId = "rbxassetid://106771433236453", TextureID = "rbxassetid://"},
    {Name = "Objectf298", MeshId = "rbxassetid://108579000119936", TextureID = "rbxassetid://"},
    {Name = "Objecta1a4", MeshId = "rbxassetid://129913130106964", TextureID = "rbxassetid://"},
    {Name = "Part14a6", MeshId = "rbxassetid://113116354730541", TextureID = "rbxassetid://"},
    {Name = "Part1569", MeshId = "rbxassetid://136683441743978", TextureID = "rbxassetid://"},
    {Name = "Object79cf", MeshId = "rbxassetid://91307125320550", TextureID = "rbxassetid://"},
    {Name = "Object9e66", MeshId = "rbxassetid://84742575440576", TextureID = "rbxassetid://"},
    {Name = "Objectf607", MeshId = "rbxassetid://99418192508142", TextureID = "rbxassetid://"},
    {Name = "Object0af9", MeshId = "rbxassetid://71651408808504", TextureID = "rbxassetid://"},
    {Name = "Partd6d9", MeshId = "rbxassetid://115062096835365", TextureID = "rbxassetid://"},
    {Name = "Partcb8c", MeshId = "rbxassetid://121923285833626", TextureID = "rbxassetid://"},
    {Name = "Objecta9d9", MeshId = "rbxassetid://118655480543142", TextureID = "rbxassetid://"},
    {Name = "Objectfe84", MeshId = "rbxassetid://75673474871327", TextureID = "rbxassetid://"},
    {Name = "Part9f7c", MeshId = "rbxassetid://105887940069680", TextureID = "rbxassetid://"},
    {Name = "Objectcd90", MeshId = "rbxassetid://127799695730783", TextureID = "rbxassetid://112290653070866"},
    {Name = "Part970e", MeshId = "rbxassetid://94512321710798", TextureID = "rbxassetid://"},
    {Name = "Object9092", MeshId = "rbxassetid://101585867380262", TextureID = "rbxassetid://"},
    {Name = "Part90f5", MeshId = "rbxassetid://94137401473330", TextureID = "rbxassetid://"},
    {Name = "Partbf11", MeshId = "rbxassetid://100240951668536", TextureID = "rbxassetid://"},
    {Name = "Objectc272", MeshId = "rbxassetid://121295698818740", TextureID = "rbxassetid://"},
    {Name = "Object4a13", MeshId = "rbxassetid://83055237524011", TextureID = "rbxassetid://"},
    {Name = "Object0b35", MeshId = "rbxassetid://119771714672840", TextureID = "rbxassetid://"},
    {Name = "Object0679", MeshId = "rbxassetid://94593823491877", TextureID = "rbxassetid://"},
    {Name = "Partdb10", MeshId = "rbxassetid://95433508844034", TextureID = "rbxassetid://"},
    {Name = "Objectc12f", MeshId = "rbxassetid://110667746699726", TextureID = "rbxassetid://"},
    {Name = "Objectea29", MeshId = "rbxassetid://117246951092591", TextureID = "rbxassetid://"},
    {Name = "Part8627", MeshId = "rbxassetid://114402147866287", TextureID = "rbxassetid://"},
    {Name = "Objecta24f", MeshId = "rbxassetid://103987812141337", TextureID = "rbxassetid://"},
    {Name = "Objectca71", MeshId = "rbxassetid://135283890151083", TextureID = "rbxassetid://"},
    {Name = "Object9ae8", MeshId = "rbxassetid://72077133631618", TextureID = "rbxassetid://"},
    {Name = "Part4b8e", MeshId = "rbxassetid://91687657338774", TextureID = "rbxassetid://"},
    {Name = "Parte7fa", MeshId = "rbxassetid://106326752120738", TextureID = "rbxassetid://"},
    {Name = "Object7939", MeshId = "rbxassetid://125377685021669", TextureID = "rbxassetid://"},
    {Name = "Object2022", MeshId = "rbxassetid://95007877292174", TextureID = "rbxassetid://"},
    {Name = "Object8729", MeshId = "rbxassetid://129913904717622", TextureID = "rbxassetid://"},
    {Name = "Objectd5f5", MeshId = "rbxassetid://77628722521406", TextureID = "rbxassetid://"},
    {Name = "Object681b", MeshId = "rbxassetid://104348044235443", TextureID = "rbxassetid://"},
    {Name = "Object23c1", MeshId = "rbxassetid://102189921840150", TextureID = "rbxassetid://"},
    {Name = "Partd696", MeshId = "rbxassetid://116857378677856", TextureID = "rbxassetid://"},
    {Name = "Part0188", MeshId = "rbxassetid://105124910093069", TextureID = "rbxassetid://"},
    {Name = "Objectf59a", MeshId = "rbxassetid://80741007850649", TextureID = "rbxassetid://"},
    {Name = "Objectd445", MeshId = "rbxassetid://77533780402361", TextureID = "rbxassetid://"},
    {Name = "Object64a2", MeshId = "rbxassetid://113652891498426", TextureID = "rbxassetid://"},
    {Name = "Part47b7", MeshId = "rbxassetid://111770991045341", TextureID = "rbxassetid://"},
    {Name = "Object39ac", MeshId = "rbxassetid://80915617296043", TextureID = "rbxassetid://"},
    {Name = "Parte3fa", MeshId = "rbxassetid://126363171046451", TextureID = "rbxassetid://"},
    {Name = "Partaf70", MeshId = "rbxassetid://119037338604111", TextureID = "rbxassetid://"},
    {Name = "Object0046", MeshId = "rbxassetid://100915777446301", TextureID = "rbxassetid://"},
    {Name = "Object4ad8", MeshId = "rbxassetid://92457577627179", TextureID = "rbxassetid://"},
    {Name = "Parta511", MeshId = "rbxassetid://114567976070287", TextureID = "rbxassetid://"},
    {Name = "Part590a", MeshId = "rbxassetid://122114592960439", TextureID = "rbxassetid://"},
    {Name = "Objecteff1", MeshId = "rbxassetid://90374553100176", TextureID = "rbxassetid://"},
    {Name = "Object457b", MeshId = "rbxassetid://83662461885355", TextureID = "rbxassetid://"},
    {Name = "Part65fa", MeshId = "rbxassetid://121053184126370", TextureID = "rbxassetid://"},
    {Name = "Objectd482", MeshId = "rbxassetid://74370749513629", TextureID = "rbxassetid://"},
    {Name = "Part7bb3", MeshId = "rbxassetid://98029286458537", TextureID = "rbxassetid://"},
    {Name = "Partc587", MeshId = "rbxassetid://95102687225595", TextureID = "rbxassetid://"},
    {Name = "Objectd179", MeshId = "rbxassetid://103086433409654", TextureID = "rbxassetid://"},
    {Name = "Part3daa", MeshId = "rbxassetid://105935635271574", TextureID = "rbxassetid://"},
    {Name = "Part594c", MeshId = "rbxassetid://80498604895847", TextureID = "rbxassetid://"},
    {Name = "Part3bdd", MeshId = "rbxassetid://83572878462284", TextureID = "rbxassetid://"},
    {Name = "Object97ef", MeshId = "rbxassetid://102220064066405", TextureID = "rbxassetid://"},
    {Name = "Partdf52", MeshId = "rbxassetid://96979002837494", TextureID = "rbxassetid://"},
    {Name = "Objecte9c5", MeshId = "rbxassetid://82096926460706", TextureID = "rbxassetid://"},
    {Name = "Part1cda", MeshId = "rbxassetid://96682802018191", TextureID = "rbxassetid://"},
    {Name = "Partd680", MeshId = "rbxassetid://96039529523375", TextureID = "rbxassetid://"},
    {Name = "Part18fb", MeshId = "rbxassetid://85926453991069", TextureID = "rbxassetid://"},
    {Name = "Object9744", MeshId = "rbxassetid://122604674006212", TextureID = "rbxassetid://"},
    {Name = "Part7537", MeshId = "rbxassetid://138168728398891", TextureID = "rbxassetid://"},
    {Name = "Part968b", MeshId = "rbxassetid://91938493580105", TextureID = "rbxassetid://"},
    {Name = "Part2a84", MeshId = "rbxassetid://114496303750659", TextureID = "rbxassetid://"},
    {Name = "Objecte4a1", MeshId = "rbxassetid://121779093036250", TextureID = "rbxassetid://"},
    {Name = "Part18b6", MeshId = "rbxassetid://73395914291937", TextureID = "rbxassetid://"},
    {Name = "Part7b80", MeshId = "rbxassetid://86017492087152", TextureID = "rbxassetid://"},
    {Name = "Part1326", MeshId = "rbxassetid://125325185029497", TextureID = "rbxassetid://"},
    {Name = "Objectbf62", MeshId = "rbxassetid://117448562007135", TextureID = "rbxassetid://"},
    {Name = "Partd656", MeshId = "rbxassetid://108559343072273", TextureID = "rbxassetid://"},
    {Name = "Part020a", MeshId = "rbxassetid://87293309595773", TextureID = "rbxassetid://"},
    {Name = "Object7869", MeshId = "rbxassetid://78049716606131", TextureID = "rbxassetid://"},
    {Name = "Parte600", MeshId = "rbxassetid://104094782482477", TextureID = "rbxassetid://"},
    {Name = "Object865f", MeshId = "rbxassetid://101995506024263", TextureID = "rbxassetid://"},
    {Name = "Objectbfa9", MeshId = "rbxassetid://82108967762924", TextureID = "rbxassetid://"},
    {Name = "Part2025", MeshId = "rbxassetid://126329925756672", TextureID = "rbxassetid://"},
    {Name = "Part4d9c", MeshId = "rbxassetid://104351672060958", TextureID = "rbxassetid://"},
    {Name = "Part9c7b", MeshId = "rbxassetid://126102944066320", TextureID = "rbxassetid://"},
    {Name = "Part30a2", MeshId = "rbxassetid://121734118737678", TextureID = "rbxassetid://"},
    {Name = "Part71b2", MeshId = "rbxassetid://113928037895195", TextureID = "rbxassetid://"},
    {Name = "Objectb8f3", MeshId = "rbxassetid://94133525803473", TextureID = "rbxassetid://"},
    {Name = "Part439e", MeshId = "rbxassetid://91304644742641", TextureID = "rbxassetid://"},
    {Name = "Object2a42", MeshId = "rbxassetid://88171910238808", TextureID = "rbxassetid://"},
    {Name = "Partc28b", MeshId = "rbxassetid://102326847572202", TextureID = "rbxassetid://"},
    {Name = "Partbf62", MeshId = "rbxassetid://93574969518579", TextureID = "rbxassetid://"},
    {Name = "Part003d", MeshId = "rbxassetid://130016692488945", TextureID = "rbxassetid://"},
    {Name = "Partbadf", MeshId = "rbxassetid://135705510845007", TextureID = "rbxassetid://"},
    {Name = "Objectefa4", MeshId = "rbxassetid://127871867875516", TextureID = "rbxassetid://"},
    {Name = "Partfea4", MeshId = "rbxassetid://136723366165636", TextureID = "rbxassetid://"},
    {Name = "Object345c", MeshId = "rbxassetid://129096074496328", TextureID = "rbxassetid://"},
    {Name = "Partca39", MeshId = "rbxassetid://71390162590849", TextureID = "rbxassetid://"},
    {Name = "Objectdc30", MeshId = "rbxassetid://86872628566993", TextureID = "rbxassetid://"},
    {Name = "Parta054", MeshId = "rbxassetid://107347935639584", TextureID = "rbxassetid://"},
    {Name = "Objectb967", MeshId = "rbxassetid://134946836749276", TextureID = "rbxassetid://"},
    {Name = "Objected68", MeshId = "rbxassetid://106851580773669", TextureID = "rbxassetid://"},
    {Name = "Part1308", MeshId = "rbxassetid://77803637645001", TextureID = "rbxassetid://"},
    {Name = "Part3934", MeshId = "rbxassetid://93512361043582", TextureID = "rbxassetid://"},
    {Name = "Part3904", MeshId = "rbxassetid://126448375244630", TextureID = "rbxassetid://"},
    {Name = "Object67c0", MeshId = "rbxassetid://71646426171674", TextureID = "rbxassetid://"},
    {Name = "Objectdda5", MeshId = "rbxassetid://102588828477935", TextureID = "rbxassetid://"},
    {Name = "Part6373", MeshId = "rbxassetid://94668099361063", TextureID = "rbxassetid://"},
    {Name = "Object635c", MeshId = "rbxassetid://111660769377555", TextureID = "rbxassetid://"},
    {Name = "Object3406", MeshId = "rbxassetid://119120852555799", TextureID = "rbxassetid://"},
    {Name = "Part12d4", MeshId = "rbxassetid://80218757152102", TextureID = "rbxassetid://"},
    {Name = "Object7580", MeshId = "rbxassetid://76527132140173", TextureID = "rbxassetid://"},
    {Name = "Part112b", MeshId = "rbxassetid://126241783937517", TextureID = "rbxassetid://"},
    {Name = "Objectea57", MeshId = "rbxassetid://127832417844439", TextureID = "rbxassetid://"},
    {Name = "Objectb7e6", MeshId = "rbxassetid://83429380375568", TextureID = "rbxassetid://"},
    {Name = "Object430a", MeshId = "rbxassetid://135889128108330", TextureID = "rbxassetid://"},
    {Name = "Part19c3", MeshId = "rbxassetid://103129301963229", TextureID = "rbxassetid://"},
    {Name = "Object7b2c", MeshId = "rbxassetid://117477960579695", TextureID = "rbxassetid://"},
    {Name = "Part03b6", MeshId = "rbxassetid://81014014231044", TextureID = "rbxassetid://"},
    {Name = "Part6054", MeshId = "rbxassetid://91649349388798", TextureID = "rbxassetid://"},
    {Name = "Part6c02", MeshId = "rbxassetid://116328748869104", TextureID = "rbxassetid://"},
    {Name = "Object987a", MeshId = "rbxassetid://84534117725835", TextureID = "rbxassetid://"},
    {Name = "Object907d", MeshId = "rbxassetid://107920407017154", TextureID = "rbxassetid://"},
    {Name = "Objecta488", MeshId = "rbxassetid://113951729649637", TextureID = "rbxassetid://"},
    {Name = "Object7811", MeshId = "rbxassetid://93457835425790", TextureID = "rbxassetid://"},
    {Name = "Object1d4a", MeshId = "rbxassetid://87511923469150", TextureID = "rbxassetid://"},
    {Name = "Part81cd", MeshId = "rbxassetid://71855094851490", TextureID = "rbxassetid://"},
    {Name = "Object6d63", MeshId = "rbxassetid://99513762566723", TextureID = "rbxassetid://"},
    {Name = "Object3f38", MeshId = "rbxassetid://95842184269138", TextureID = "rbxassetid://"},
    {Name = "Objecte85d", MeshId = "rbxassetid://106591959232161", TextureID = "rbxassetid://"},
    {Name = "Part7d2f", MeshId = "rbxassetid://116263607670760", TextureID = "rbxassetid://"},
    {Name = "Objecta189", MeshId = "rbxassetid://73249616131784", TextureID = "rbxassetid://"},
    {Name = "Object5092", MeshId = "rbxassetid://95105175759742", TextureID = "rbxassetid://"},
    {Name = "Part3728", MeshId = "rbxassetid://106303420731036", TextureID = "rbxassetid://"},
    {Name = "Objecta8ce", MeshId = "rbxassetid://117680119110879", TextureID = "rbxassetid://"},
    {Name = "Object942f", MeshId = "rbxassetid://112629598428556", TextureID = "rbxassetid://"},
    {Name = "Part1de0", MeshId = "rbxassetid://90105889657539", TextureID = "rbxassetid://"},
    {Name = "Part531b", MeshId = "rbxassetid://89056804478406", TextureID = "rbxassetid://"},
    {Name = "Object4431", MeshId = "rbxassetid://125534376101581", TextureID = "rbxassetid://"},
    {Name = "Objectc676", MeshId = "rbxassetid://71360446214602", TextureID = "rbxassetid://"},
    {Name = "Objectc78d", MeshId = "rbxassetid://70675753732232", TextureID = "rbxassetid://"},
    {Name = "Objecte08d", MeshId = "rbxassetid://80853301488994", TextureID = "rbxassetid://"},
    {Name = "Objectbaa3", MeshId = "rbxassetid://108309809803160", TextureID = "rbxassetid://"},
    {Name = "Partd862", MeshId = "rbxassetid://74400816311930", TextureID = "rbxassetid://"},
    {Name = "Objecte021", MeshId = "rbxassetid://77395727071776", TextureID = "rbxassetid://"},
    {Name = "Partb43d", MeshId = "rbxassetid://131692492075084", TextureID = "rbxassetid://"},
    {Name = "Object841e", MeshId = "rbxassetid://129107540048954", TextureID = "rbxassetid://"},
    {Name = "Object47dc", MeshId = "rbxassetid://104810820583953", TextureID = "rbxassetid://"},
    {Name = "Part4e07", MeshId = "rbxassetid://108784166772722", TextureID = "rbxassetid://"},
    {Name = "Object391b", MeshId = "rbxassetid://105703478321536", TextureID = "rbxassetid://"},
    {Name = "Part2eb9", MeshId = "rbxassetid://135380904594012", TextureID = "rbxassetid://"},
    {Name = "Object7286", MeshId = "rbxassetid://90061541271232", TextureID = "rbxassetid://"},
    {Name = "Objectbaa8", MeshId = "rbxassetid://87820061751913", TextureID = "rbxassetid://"},
    {Name = "Object9485", MeshId = "rbxassetid://109429628885010", TextureID = "rbxassetid://"},
    {Name = "Object0008", MeshId = "rbxassetid://132714467188411", TextureID = "rbxassetid://"},
    {Name = "Objectbddc", MeshId = "rbxassetid://131978009099265", TextureID = "rbxassetid://96984891921657"},
    {Name = "Partcbbe", MeshId = "rbxassetid://108247568548217", TextureID = "rbxassetid://"},
    {Name = "Object0ae9", MeshId = "rbxassetid://127892298582768", TextureID = "rbxassetid://"},
    {Name = "Partf661", MeshId = "rbxassetid://73818791700733", TextureID = "rbxassetid://"},
    {Name = "Partb4c9", MeshId = "rbxassetid://135198206324175", TextureID = "rbxassetid://"},
    {Name = "Object00b1", MeshId = "rbxassetid://133290460944865", TextureID = "rbxassetid://"},
    {Name = "Object15a4", MeshId = "rbxassetid://139273765663571", TextureID = "rbxassetid://"},
    {Name = "Object715a", MeshId = "rbxassetid://127158093821315", TextureID = "rbxassetid://"},
    {Name = "Objectb209", MeshId = "rbxassetid://124759574058485", TextureID = "rbxassetid://"},
    {Name = "Object648e", MeshId = "rbxassetid://79311184850649", TextureID = "rbxassetid://"},
    {Name = "Part1fd5", MeshId = "rbxassetid://112882503583977", TextureID = "rbxassetid://"},
    {Name = "Part1b66", MeshId = "rbxassetid://86340434881010", TextureID = "rbxassetid://"},
    {Name = "Object74af", MeshId = "rbxassetid://129075282364524", TextureID = "rbxassetid://"},
    {Name = "Part5add", MeshId = "rbxassetid://82294522255912", TextureID = "rbxassetid://"},
    {Name = "Object2c6e", MeshId = "rbxassetid://138520038899978", TextureID = "rbxassetid://"},
    {Name = "Part680f", MeshId = "rbxassetid://124962414348850", TextureID = "rbxassetid://"},
    {Name = "Part0ef7", MeshId = "rbxassetid://82095734044290", TextureID = "rbxassetid://"},
    {Name = "Object41bc", MeshId = "rbxassetid://103876806472475", TextureID = "rbxassetid://"},
    {Name = "Objectcc6f", MeshId = "rbxassetid://114919395589310", TextureID = "rbxassetid://"},
    {Name = "Partd6a7", MeshId = "rbxassetid://94247272689685", TextureID = "rbxassetid://"},
    {Name = "Object4d25", MeshId = "rbxassetid://133927977940052", TextureID = "rbxassetid://"},
    {Name = "Part5635", MeshId = "rbxassetid://77335765414527", TextureID = "rbxassetid://"},
    {Name = "Partba44", MeshId = "rbxassetid://106735740785797", TextureID = "rbxassetid://"},
    {Name = "Object247d", MeshId = "rbxassetid://120145800315320", TextureID = "rbxassetid://"},
    {Name = "Objectb859", MeshId = "rbxassetid://79238177287873", TextureID = "rbxassetid://"},
    {Name = "Object9301", MeshId = "rbxassetid://102150934043505", TextureID = "rbxassetid://"},
    {Name = "Object5507", MeshId = "rbxassetid://88934675419601", TextureID = "rbxassetid://"},
    {Name = "Objectd8ea", MeshId = "rbxassetid://74987996504721", TextureID = "rbxassetid://"},
    {Name = "Object25f9", MeshId = "rbxassetid://117911067863146", TextureID = "rbxassetid://"},
    {Name = "Object0b7e", MeshId = "rbxassetid://114328543435856", TextureID = "rbxassetid://"},
    {Name = "Objecte3e5", MeshId = "rbxassetid://130304113199309", TextureID = "rbxassetid://"},
    {Name = "Part21d5", MeshId = "rbxassetid://105284933771861", TextureID = "rbxassetid://"},
    {Name = "Object32e9", MeshId = "rbxassetid://123462621208906", TextureID = "rbxassetid://"},
    {Name = "Partd5d4", MeshId = "rbxassetid://99757346723367", TextureID = "rbxassetid://"},
    {Name = "Partfd97", MeshId = "rbxassetid://78941634008519", TextureID = "rbxassetid://"},
    {Name = "Objectf491", MeshId = "rbxassetid://70529730223310", TextureID = "rbxassetid://"},
    {Name = "Object5778", MeshId = "rbxassetid://130729540875341", TextureID = "rbxassetid://"},
    {Name = "Objectbbe5", MeshId = "rbxassetid://94092532333834", TextureID = "rbxassetid://"},
    {Name = "Part6767", MeshId = "rbxassetid://98956359536838", TextureID = "rbxassetid://"},
    {Name = "Objectfaa1", MeshId = "rbxassetid://85386183438733", TextureID = "rbxassetid://"},
    {Name = "Object5932", MeshId = "rbxassetid://112090875448302", TextureID = "rbxassetid://"},
    {Name = "Object52a0", MeshId = "rbxassetid://105461735205960", TextureID = "rbxassetid://"},
    {Name = "Partf863", MeshId = "rbxassetid://126793364066337", TextureID = "rbxassetid://"},
    {Name = "Partf902", MeshId = "rbxassetid://70483890991759", TextureID = "rbxassetid://"},
    {Name = "Part4892", MeshId = "rbxassetid://87779249582047", TextureID = "rbxassetid://"},
    {Name = "Objectbf20", MeshId = "rbxassetid://139236500612215", TextureID = "rbxassetid://"},
    {Name = "Part8480", MeshId = "rbxassetid://97462474238401", TextureID = "rbxassetid://"},
    {Name = "Part334e", MeshId = "rbxassetid://102785483778278", TextureID = "rbxassetid://"},
    {Name = "Part51a6", MeshId = "rbxassetid://82938217953252", TextureID = "rbxassetid://"},
    {Name = "Parta80c", MeshId = "rbxassetid://120139408403661", TextureID = "rbxassetid://"},
    {Name = "Part6123", MeshId = "rbxassetid://124032246442192", TextureID = "rbxassetid://"},
    {Name = "Part73ea", MeshId = "rbxassetid://125490023740649", TextureID = "rbxassetid://"},
    {Name = "Partb00d", MeshId = "rbxassetid://134580353960847", TextureID = "rbxassetid://"},
    {Name = "Object36b6", MeshId = "rbxassetid://118295306878876", TextureID = "rbxassetid://"},
    {Name = "Object26d7", MeshId = "rbxassetid://82943692646498", TextureID = "rbxassetid://"},
    {Name = "Object6527", MeshId = "rbxassetid://90643867451697", TextureID = "rbxassetid://"},
    {Name = "Partb4f3", MeshId = "rbxassetid://117462494566786", TextureID = "rbxassetid://"},
    {Name = "Part8db7", MeshId = "rbxassetid://120928655560595", TextureID = "rbxassetid://"},
    {Name = "Partf681", MeshId = "rbxassetid://114719804207474", TextureID = "rbxassetid://"},
    {Name = "Objectaf4a", MeshId = "rbxassetid://135190368998896", TextureID = "rbxassetid://"},
    {Name = "Part60e9", MeshId = "rbxassetid://83829247637312", TextureID = "rbxassetid://"},
    {Name = "Part674e", MeshId = "rbxassetid://89669946437234", TextureID = "rbxassetid://102193368456602"},
    {Name = "Part7276", MeshId = "rbxassetid://92400498904046", TextureID = "rbxassetid://"},
    {Name = "Part0b09", MeshId = "rbxassetid://120889523163487", TextureID = "rbxassetid://"},
    {Name = "Part9519", MeshId = "rbxassetid://132820489428814", TextureID = "rbxassetid://"},
    {Name = "Object7168", MeshId = "rbxassetid://117504816043887", TextureID = "rbxassetid://"},
    {Name = "Object803a", MeshId = "rbxassetid://88406878431508", TextureID = "rbxassetid://"},
    {Name = "Partc0b8", MeshId = "rbxassetid://94619208698824", TextureID = "rbxassetid://"},
    {Name = "Partc541", MeshId = "rbxassetid://70720275074490", TextureID = "rbxassetid://"},
    {Name = "Objectccee", MeshId = "rbxassetid://98170717608516", TextureID = "rbxassetid://"},
    {Name = "Part33a1", MeshId = "rbxassetid://133055443790294", TextureID = "rbxassetid://"},
    {Name = "Objectb0c3", MeshId = "rbxassetid://97119434483358", TextureID = "rbxassetid://"},
    {Name = "Object9d15", MeshId = "rbxassetid://117010727853758", TextureID = "rbxassetid://"},
    {Name = "Object81a1", MeshId = "rbxassetid://101961285301616", TextureID = "rbxassetid://"},
    {Name = "Part02f3", MeshId = "rbxassetid://79080374232012", TextureID = "rbxassetid://"},
    {Name = "Object4145", MeshId = "rbxassetid://116183436288349", TextureID = "rbxassetid://"},
    {Name = "Object15c7", MeshId = "rbxassetid://115697742072528", TextureID = "rbxassetid://"},
    {Name = "Object54b9", MeshId = "rbxassetid://78408975979595", TextureID = "rbxassetid://"},
    {Name = "Objectd76e", MeshId = "rbxassetid://95585717489690", TextureID = "rbxassetid://"},
    {Name = "Object9873", MeshId = "rbxassetid://110558546457274", TextureID = "rbxassetid://"},
    {Name = "Objecta098", MeshId = "rbxassetid://126847054739027", TextureID = "rbxassetid://"},
    {Name = "Part59c2", MeshId = "rbxassetid://106961266438343", TextureID = "rbxassetid://"},
    {Name = "Part9710", MeshId = "rbxassetid://113226190082894", TextureID = "rbxassetid://"},
    {Name = "Part7aca", MeshId = "rbxassetid://85069501659595", TextureID = "rbxassetid://"},
    {Name = "Partb3a6", MeshId = "rbxassetid://140244866158895", TextureID = "rbxassetid://"},
    {Name = "Objectbb91", MeshId = "rbxassetid://128710818864138", TextureID = "rbxassetid://"},
    {Name = "Object6a5d", MeshId = "rbxassetid://97664296654404", TextureID = "rbxassetid://"},
    {Name = "Objectf859", MeshId = "rbxassetid://82445084358833", TextureID = "rbxassetid://"},
    {Name = "Partcef9", MeshId = "rbxassetid://115569072510396", TextureID = "rbxassetid://"},
    {Name = "Part82ca", MeshId = "rbxassetid://118584051307691", TextureID = "rbxassetid://"},
    {Name = "Objectfb15", MeshId = "rbxassetid://119049369270606", TextureID = "rbxassetid://"},
    {Name = "Partf0b5", MeshId = "rbxassetid://116983743658843", TextureID = "rbxassetid://"},
    {Name = "Objectc915", MeshId = "rbxassetid://121124566725568", TextureID = "rbxassetid://"},
    {Name = "Partcef2", MeshId = "rbxassetid://103899467900648", TextureID = "rbxassetid://"},
    {Name = "Parte69a", MeshId = "rbxassetid://109234660242317", TextureID = "rbxassetid://"},
    {Name = "Part615e", MeshId = "rbxassetid://121963492387682", TextureID = "rbxassetid://"},
    {Name = "Object28a2", MeshId = "rbxassetid://134202339315230", TextureID = "rbxassetid://"},
    {Name = "Object0b76", MeshId = "rbxassetid://108393876085174", TextureID = "rbxassetid://"},
    {Name = "Part7b0e", MeshId = "rbxassetid://70557161431401", TextureID = "rbxassetid://"},
    {Name = "Partea0e", MeshId = "rbxassetid://105313724065609", TextureID = "rbxassetid://"},
    {Name = "Part5ad9", MeshId = "rbxassetid://121077719218041", TextureID = "rbxassetid://79276800030766"},
    {Name = "Partad69", MeshId = "rbxassetid://103050646115729", TextureID = "rbxassetid://"},
    {Name = "Object2276", MeshId = "rbxassetid://70709248117183", TextureID = "rbxassetid://"},
    {Name = "Part0424", MeshId = "rbxassetid://108957777195661", TextureID = "rbxassetid://"},
    {Name = "Objectb264", MeshId = "rbxassetid://139676910394923", TextureID = "rbxassetid://"},
    {Name = "Object2843", MeshId = "rbxassetid://129520296528808", TextureID = "rbxassetid://114826358692467"},
    {Name = "Partad6b", MeshId = "rbxassetid://82502879823282", TextureID = "rbxassetid://"},
    {Name = "Object61be", MeshId = "rbxassetid://127110365788087", TextureID = "rbxassetid://"},
    {Name = "Part1fc2", MeshId = "rbxassetid://74062070575385", TextureID = "rbxassetid://"},
    {Name = "Object254e", MeshId = "rbxassetid://124431625247455", TextureID = "rbxassetid://"},
    {Name = "Objectcc74", MeshId = "rbxassetid://116814836528121", TextureID = "rbxassetid://"},
    {Name = "Part4ce9", MeshId = "rbxassetid://100947136810140", TextureID = "rbxassetid://"},
    {Name = "Objecte812", MeshId = "rbxassetid://92241843386394", TextureID = "rbxassetid://"},
    {Name = "Part3853", MeshId = "rbxassetid://93338887329984", TextureID = "rbxassetid://"},
    {Name = "Part49dc", MeshId = "rbxassetid://128510920801956", TextureID = "rbxassetid://"},
    {Name = "Partff12", MeshId = "rbxassetid://123084350606921", TextureID = "rbxassetid://"},
    {Name = "Objectcbcd", MeshId = "rbxassetid://79104859031474", TextureID = "rbxassetid://"},
    {Name = "Object30ff", MeshId = "rbxassetid://111537876140971", TextureID = "rbxassetid://"},
    {Name = "Partebae", MeshId = "rbxassetid://135838193249905", TextureID = "rbxassetid://"},
    {Name = "Object7cb7", MeshId = "rbxassetid://77515701160761", TextureID = "rbxassetid://"},
    {Name = "Objectd48e", MeshId = "rbxassetid://132319253597542", TextureID = "rbxassetid://138516098593018"},
    {Name = "Partdac6", MeshId = "rbxassetid://71978886820017", TextureID = "rbxassetid://"},
    {Name = "Part148f", MeshId = "rbxassetid://78447972493437", TextureID = "rbxassetid://"},
    {Name = "Objectf240", MeshId = "rbxassetid://133469820768962", TextureID = "rbxassetid://"},
    {Name = "Object722d", MeshId = "rbxassetid://100859031566546", TextureID = "rbxassetid://"},
    {Name = "Part1c25", MeshId = "rbxassetid://118395446608829", TextureID = "rbxassetid://"},
    {Name = "Part7a2f", MeshId = "rbxassetid://125123151901210", TextureID = "rbxassetid://"},
    {Name = "Objectd667", MeshId = "rbxassetid://122010296878863", TextureID = "rbxassetid://"},
    {Name = "Object7b80", MeshId = "rbxassetid://121992417974891", TextureID = "rbxassetid://"},
    {Name = "Objectec9b", MeshId = "rbxassetid://138985787037385", TextureID = "rbxassetid://"},
    {Name = "Part9232", MeshId = "rbxassetid://132702938733207", TextureID = "rbxassetid://"},
    {Name = "Part5a91", MeshId = "rbxassetid://77388445530577", TextureID = "rbxassetid://"},
    {Name = "Part4e03", MeshId = "rbxassetid://105882939991806", TextureID = "rbxassetid://"},
    {Name = "Objectc5d6", MeshId = "rbxassetid://101087902450999", TextureID = "rbxassetid://"},
    {Name = "Part53f2", MeshId = "rbxassetid://84157840421082", TextureID = "rbxassetid://"},
    {Name = "Objecte23b", MeshId = "rbxassetid://119254165703429", TextureID = "rbxassetid://"},
    {Name = "Objectc3aa", MeshId = "rbxassetid://115169360072712", TextureID = "rbxassetid://"},
    {Name = "Part6df3", MeshId = "rbxassetid://78852434222045", TextureID = "rbxassetid://"},
    {Name = "Object04c5", MeshId = "rbxassetid://77944906937375", TextureID = "rbxassetid://"},
    {Name = "Part8d03", MeshId = "rbxassetid://101727696534741", TextureID = "rbxassetid://"},
    {Name = "Object0658", MeshId = "rbxassetid://80624612961246", TextureID = "rbxassetid://"},
    {Name = "Objectdbc8", MeshId = "rbxassetid://122028104211601", TextureID = "rbxassetid://"},
    {Name = "Part2ebe", MeshId = "rbxassetid://135945144866680", TextureID = "rbxassetid://"},
    {Name = "Part0d58", MeshId = "rbxassetid://96657559438912", TextureID = "rbxassetid://"},
    {Name = "Part10bb", MeshId = "rbxassetid://109658739697550", TextureID = "rbxassetid://"},
    {Name = "Part461a", MeshId = "rbxassetid://102856028245181", TextureID = "rbxassetid://"},
    {Name = "Parte7ab", MeshId = "rbxassetid://92214516566857", TextureID = "rbxassetid://"},
    {Name = "Object90d5", MeshId = "rbxassetid://97146542235469", TextureID = "rbxassetid://"},
    {Name = "Part57f4", MeshId = "rbxassetid://89797667556280", TextureID = "rbxassetid://"},
    {Name = "Part8e8a", MeshId = "rbxassetid://99548522248113", TextureID = "rbxassetid://"},
    {Name = "Objectffa3", MeshId = "rbxassetid://72145367623111", TextureID = "rbxassetid://"},
    {Name = "Object9bd8", MeshId = "rbxassetid://91839892427898", TextureID = "rbxassetid://"},
    {Name = "Partd28f", MeshId = "rbxassetid://137343570298529", TextureID = "rbxassetid://"},
    {Name = "Parta603", MeshId = "rbxassetid://92153851860351", TextureID = "rbxassetid://"},
    {Name = "Part4462", MeshId = "rbxassetid://74031048219396", TextureID = "rbxassetid://"},
    {Name = "Partc65c", MeshId = "rbxassetid://89937651561293", TextureID = "rbxassetid://"},
    {Name = "Object6ab7", MeshId = "rbxassetid://125030704178680", TextureID = "rbxassetid://"},
    {Name = "Part502f", MeshId = "rbxassetid://96501897290856", TextureID = "rbxassetid://"},
    {Name = "Part35b9", MeshId = "rbxassetid://136787809817626", TextureID = "rbxassetid://"},
    {Name = "Objectd0ee", MeshId = "rbxassetid://70898322935282", TextureID = "rbxassetid://"},
    {Name = "Objecte59c", MeshId = "rbxassetid://87008193331637", TextureID = "rbxassetid://"},
    {Name = "Objectcd4a", MeshId = "rbxassetid://76334832053164", TextureID = "rbxassetid://"},
    {Name = "Object3962", MeshId = "rbxassetid://130729528201732", TextureID = "rbxassetid://"},
    {Name = "Partec7a", MeshId = "rbxassetid://106655628390867", TextureID = "rbxassetid://"},
    {Name = "Object896f", MeshId = "rbxassetid://134976606721139", TextureID = "rbxassetid://"},
    {Name = "Part646e", MeshId = "rbxassetid://80129257004658", TextureID = "rbxassetid://"},
    {Name = "Objectd757", MeshId = "rbxassetid://139491541713978", TextureID = "rbxassetid://"},
    {Name = "Objectf53b", MeshId = "rbxassetid://80549748966670", TextureID = "rbxassetid://"},
    {Name = "Object9e7b", MeshId = "rbxassetid://126591919556517", TextureID = "rbxassetid://"},
    {Name = "Partd860", MeshId = "rbxassetid://76591238446954", TextureID = "rbxassetid://"},
    {Name = "Part906e", MeshId = "rbxassetid://119991539510083", TextureID = "rbxassetid://"},
    {Name = "Part8bbf", MeshId = "rbxassetid://79674495404198", TextureID = "rbxassetid://"},
    {Name = "Part8075", MeshId = "rbxassetid://79879039117159", TextureID = "rbxassetid://"},
    {Name = "Object181b", MeshId = "rbxassetid://128397917671785", TextureID = "rbxassetid://"},
    {Name = "Partdf34", MeshId = "rbxassetid://119888029525575", TextureID = "rbxassetid://"},
    {Name = "Object0ad9", MeshId = "rbxassetid://100534158637306", TextureID = "rbxassetid://"},
    {Name = "Object199c", MeshId = "rbxassetid://132337585050167", TextureID = "rbxassetid://"},
    {Name = "Part7359", MeshId = "rbxassetid://71438112259502", TextureID = "rbxassetid://"},
    {Name = "Part28cf", MeshId = "rbxassetid://86937837193729", TextureID = "rbxassetid://"},
    {Name = "Part6226", MeshId = "rbxassetid://88001932218236", TextureID = "rbxassetid://"},
    {Name = "Object041d", MeshId = "rbxassetid://121043712131917", TextureID = "rbxassetid://"},
    {Name = "Object2861", MeshId = "rbxassetid://112891752274247", TextureID = "rbxassetid://"},
    {Name = "Part9592", MeshId = "rbxassetid://71912944657890", TextureID = "rbxassetid://"},
    {Name = "Objectd381", MeshId = "rbxassetid://140662404195553", TextureID = "rbxassetid://"},
    {Name = "Object61bc", MeshId = "rbxassetid://130197518828741", TextureID = "rbxassetid://"},
    {Name = "Objectdefb", MeshId = "rbxassetid://126171825057959", TextureID = "rbxassetid://"},
    {Name = "Partd6d0", MeshId = "rbxassetid://84513275369900", TextureID = "rbxassetid://"},
    {Name = "Object7c04", MeshId = "rbxassetid://77293830466704", TextureID = "rbxassetid://"},
    {Name = "Object7387", MeshId = "rbxassetid://129499863627446", TextureID = "rbxassetid://"},
    {Name = "Part973f", MeshId = "rbxassetid://116734124950736", TextureID = "rbxassetid://"},
    {Name = "Partd864", MeshId = "rbxassetid://98269502356293", TextureID = "rbxassetid://"},
    {Name = "Part62d5", MeshId = "rbxassetid://137133976808396", TextureID = "rbxassetid://"},
    {Name = "Part3733", MeshId = "rbxassetid://119944433024400", TextureID = "rbxassetid://"},
    {Name = "Partbeb4", MeshId = "rbxassetid://78407351382199", TextureID = "rbxassetid://"},
    {Name = "Objecte5a9", MeshId = "rbxassetid://98130893484487", TextureID = "rbxassetid://"},
    {Name = "Object1719", MeshId = "rbxassetid://104138094872107", TextureID = "rbxassetid://"},
    {Name = "Part31e2", MeshId = "rbxassetid://112475139643292", TextureID = "rbxassetid://"},
    {Name = "Object683d", MeshId = "rbxassetid://97674841454525", TextureID = "rbxassetid://"},
    {Name = "Object5dec", MeshId = "rbxassetid://138894020100915", TextureID = "rbxassetid://"},
    {Name = "Part720c", MeshId = "rbxassetid://116250081075427", TextureID = "rbxassetid://"},
    {Name = "Part9842", MeshId = "rbxassetid://107573007805061", TextureID = "rbxassetid://"},
    {Name = "Objectafb4", MeshId = "rbxassetid://77581009275331", TextureID = "rbxassetid://"},
    {Name = "Object6f05", MeshId = "rbxassetid://112407838846378", TextureID = "rbxassetid://"},
    {Name = "Part8f81", MeshId = "rbxassetid://71981361863567", TextureID = "rbxassetid://"},
    {Name = "Part7204", MeshId = "rbxassetid://76275240946209", TextureID = "rbxassetid://"},
    {Name = "Part9b82", MeshId = "rbxassetid://81165701271456", TextureID = "rbxassetid://"},
    {Name = "Objectc022", MeshId = "rbxassetid://110421128193506", TextureID = "rbxassetid://"},
    {Name = "Objectfb24", MeshId = "rbxassetid://106352188513849", TextureID = "rbxassetid://"},
    {Name = "Part37ee", MeshId = "rbxassetid://71730283769707", TextureID = "rbxassetid://"},
    {Name = "Object6669", MeshId = "rbxassetid://132893005283631", TextureID = "rbxassetid://"},
    {Name = "Object6dc6", MeshId = "rbxassetid://114679077441001", TextureID = "rbxassetid://"},
    {Name = "Object520b", MeshId = "rbxassetid://71781445652559", TextureID = "rbxassetid://"},
    {Name = "Objectde4a", MeshId = "rbxassetid://73705846485279", TextureID = "rbxassetid://"},
    {Name = "Objectba58", MeshId = "rbxassetid://131466307881053", TextureID = "rbxassetid://"},
    {Name = "Partd698", MeshId = "rbxassetid://124381919427147", TextureID = "rbxassetid://"},
    {Name = "Object9124", MeshId = "rbxassetid://91298980982318", TextureID = "rbxassetid://"},
    {Name = "Object08da", MeshId = "rbxassetid://107645498746168", TextureID = "rbxassetid://"},
    {Name = "Objecta248", MeshId = "rbxassetid://132457333465247", TextureID = "rbxassetid://"},
    {Name = "Part6ad8", MeshId = "rbxassetid://98666264587922", TextureID = "rbxassetid://"},
    {Name = "Object9a58", MeshId = "rbxassetid://113985067798472", TextureID = "rbxassetid://"},
    {Name = "Object8704", MeshId = "rbxassetid://114129842030872", TextureID = "rbxassetid://"},
    {Name = "Object6983", MeshId = "rbxassetid://125494727743689", TextureID = "rbxassetid://"},
    {Name = "Parte4c5", MeshId = "rbxassetid://126731271619744", TextureID = "rbxassetid://"},
    {Name = "Part8a00", MeshId = "rbxassetid://115623550712902", TextureID = "rbxassetid://"},
    {Name = "Part9aed", MeshId = "rbxassetid://106081738213054", TextureID = "rbxassetid://"},
    {Name = "Part9211", MeshId = "rbxassetid://110282689978987", TextureID = "rbxassetid://"},
    {Name = "Object8ac6", MeshId = "rbxassetid://133683181497005", TextureID = "rbxassetid://"},
    {Name = "Object6b4d", MeshId = "rbxassetid://103390675944210", TextureID = "rbxassetid://"},
    {Name = "Partb4b6", MeshId = "rbxassetid://106694786978944", TextureID = "rbxassetid://"},
    {Name = "Object0e27", MeshId = "rbxassetid://100520628699023", TextureID = "rbxassetid://"},
    {Name = "Part51ab", MeshId = "rbxassetid://113104831112883", TextureID = "rbxassetid://"},
    {Name = "Objecta196", MeshId = "rbxassetid://89130575219252", TextureID = "rbxassetid://"},
    {Name = "Part8a5a", MeshId = "rbxassetid://107451976798146", TextureID = "rbxassetid://"},
    {Name = "Object4863", MeshId = "rbxassetid://105754567848164", TextureID = "rbxassetid://"},
    {Name = "Object980f", MeshId = "rbxassetid://110745548884973", TextureID = "rbxassetid://"},
    {Name = "Objectca5e", MeshId = "rbxassetid://110287311862294", TextureID = "rbxassetid://"},
    {Name = "Part7c5c", MeshId = "rbxassetid://93206701997085", TextureID = "rbxassetid://"},
    {Name = "Objectb3d5", MeshId = "rbxassetid://78605127088901", TextureID = "rbxassetid://"},
    {Name = "Partc18c", MeshId = "rbxassetid://117514939288216", TextureID = "rbxassetid://"},
    {Name = "Part3874", MeshId = "rbxassetid://81182227414950", TextureID = "rbxassetid://"},
    {Name = "Objectd1f7", MeshId = "rbxassetid://126682440386778", TextureID = "rbxassetid://"},
    {Name = "Object53f7", MeshId = "rbxassetid://131756873546452", TextureID = "rbxassetid://"},
    {Name = "Part15df", MeshId = "rbxassetid://130660487963976", TextureID = "rbxassetid://"},
    {Name = "Object5609", MeshId = "rbxassetid://96117441174532", TextureID = "rbxassetid://"},
    {Name = "Object1d9b", MeshId = "rbxassetid://74601928739840", TextureID = "rbxassetid://"},
    {Name = "Part713c", MeshId = "rbxassetid://102542920674612", TextureID = "rbxassetid://"},
    {Name = "Objectf069", MeshId = "rbxassetid://121880653649166", TextureID = "rbxassetid://"},
    {Name = "Objectde98", MeshId = "rbxassetid://103937764620025", TextureID = "rbxassetid://"},
    {Name = "Part0aa3", MeshId = "rbxassetid://96186193825464", TextureID = "rbxassetid://"},
    {Name = "Partc402", MeshId = "rbxassetid://84431466503345", TextureID = "rbxassetid://"},
    {Name = "Partcd48", MeshId = "rbxassetid://130098945939696", TextureID = "rbxassetid://"},
    {Name = "Partee34", MeshId = "rbxassetid://135499846084936", TextureID = "rbxassetid://"},
    {Name = "Object962b", MeshId = "rbxassetid://94657781370121", TextureID = "rbxassetid://"},
    {Name = "Object1df7", MeshId = "rbxassetid://105651444257188", TextureID = "rbxassetid://"},
    {Name = "Object0752", MeshId = "rbxassetid://117518089478845", TextureID = "rbxassetid://"},
    {Name = "Objectae71", MeshId = "rbxassetid://130372493427725", TextureID = "rbxassetid://"},
    {Name = "Part7936", MeshId = "rbxassetid://104680634430262", TextureID = "rbxassetid://"},
    {Name = "Part9aab", MeshId = "rbxassetid://137270796277855", TextureID = "rbxassetid://"},
    {Name = "Partbda0", MeshId = "rbxassetid://138706673491272", TextureID = "rbxassetid://"},
    {Name = "Partfd6b", MeshId = "rbxassetid://100602979243919", TextureID = "rbxassetid://"},
    {Name = "Part8942", MeshId = "rbxassetid://106188504557865", TextureID = "rbxassetid://"},
    {Name = "Part344b", MeshId = "rbxassetid://118281018051952", TextureID = "rbxassetid://"},
    {Name = "Objectc69e", MeshId = "rbxassetid://125129121060106", TextureID = "rbxassetid://"},
    {Name = "Objectc12b", MeshId = "rbxassetid://124480976719801", TextureID = "rbxassetid://"},
    {Name = "Objectbd92", MeshId = "rbxassetid://134589154691531", TextureID = "rbxassetid://"},
    {Name = "Partfde7", MeshId = "rbxassetid://83817362458047", TextureID = "rbxassetid://"},
    {Name = "Partee99", MeshId = "rbxassetid://109235032584882", TextureID = "rbxassetid://"},
    {Name = "Part534a", MeshId = "rbxassetid://111431266032533", TextureID = "rbxassetid://"},
    {Name = "Objectb689", MeshId = "rbxassetid://114281102052665", TextureID = "rbxassetid://"},
    {Name = "Objectcf1c", MeshId = "rbxassetid://134435835580214", TextureID = "rbxassetid://"},
    {Name = "Objectfede", MeshId = "rbxassetid://115631675601845", TextureID = "rbxassetid://"},
    {Name = "Object30f4", MeshId = "rbxassetid://88787969565516", TextureID = "rbxassetid://"},
    {Name = "Objectf73b", MeshId = "rbxassetid://82353632130232", TextureID = "rbxassetid://"},
    {Name = "Part56d0", MeshId = "rbxassetid://136908149205974", TextureID = "rbxassetid://"},
    {Name = "Objecteef1", MeshId = "rbxassetid://75451319006393", TextureID = "rbxassetid://"},
    {Name = "Object4301", MeshId = "rbxassetid://73124510449731", TextureID = "rbxassetid://"},
    {Name = "Part652e", MeshId = "rbxassetid://123096762356556", TextureID = "rbxassetid://"},
    {Name = "Partf91b", MeshId = "rbxassetid://129592867075219", TextureID = "rbxassetid://"},
    {Name = "Part5fb8", MeshId = "rbxassetid://99970479092620", TextureID = "rbxassetid://"},
    {Name = "Objecta71d", MeshId = "rbxassetid://90733949553228", TextureID = "rbxassetid://"},
    {Name = "Object839c", MeshId = "rbxassetid://102113079778228", TextureID = "rbxassetid://"},
    {Name = "Part7b16", MeshId = "rbxassetid://90904953551668", TextureID = "rbxassetid://"},
    {Name = "Objectca5a", MeshId = "rbxassetid://121968356811331", TextureID = "rbxassetid://"},
    {Name = "Objecta1c2", MeshId = "rbxassetid://95139432940259", TextureID = "rbxassetid://"},
    {Name = "Partac0c", MeshId = "rbxassetid://75854460047429", TextureID = "rbxassetid://"},
    {Name = "Objectdc65", MeshId = "rbxassetid://99082187596738", TextureID = "rbxassetid://"},
    {Name = "Object2e6d", MeshId = "rbxassetid://94238689307713", TextureID = "rbxassetid://"},
    {Name = "Parte5a0", MeshId = "rbxassetid://111933878308248", TextureID = "rbxassetid://"},
}

-- Split into TEXTURED (built-in, above) and UNTEXTURED (BrainrotIDs) pools
local texturedAssets = {}
local untexturedAssets = {}
for _, a in ipairs(brainrotAssets) do
	if a.TextureID and a.TextureID ~= "" and a.TextureID ~= "rbxassetid://" then
		table.insert(texturedAssets, a)
	else
		table.insert(untexturedAssets, a)
	end
end

local success, extraAssets = pcall(function()
	return require(script.Parent.BrainrotIDs)
end)
if success and extraAssets then
	for _, asset in ipairs(extraAssets) do
		table.insert(brainrotAssets, asset)
		if asset.TextureID and asset.TextureID ~= "" and asset.TextureID ~= "rbxassetid://" then
			table.insert(texturedAssets, asset)
		else
			table.insert(untexturedAssets, asset)
		end
	end
	print("[BrainrotSystem] Loaded extras. Textured: " .. #texturedAssets .. ", Untextured: " .. #untexturedAssets)
else
	warn("[BrainrotSystem] BrainrotIDs not found. Textured: " .. #texturedAssets .. ", Untextured: " .. #untexturedAssets)
end

local function pickAsset()
	-- 70% chance to use a TEXTURED asset so they look proper
	if #texturedAssets > 0 and (math.random() < 0.70 or #untexturedAssets == 0) then
		return texturedAssets[math.random(1, #texturedAssets)]
	elseif #untexturedAssets > 0 then
		return untexturedAssets[math.random(1, #untexturedAssets)]
	else
		return brainrotAssets[math.random(1, #brainrotAssets)]
	end
end

-- ============================================
-- RARITY ROLLER
-- ============================================
local BRAINROT_TYPES = {
	{ name = "Splash", emoji = "💦", effect = "Splash", tools = {"Net", "Vacuum", "Trap", "Gauntlet"} },
	{ name = "Feathers", emoji = "🪶", effect = "Feathers", tools = {"Vacuum", "Trap", "Gauntlet"} },
	{ name = "Smoke", emoji = "💨", effect = "Smoke", tools = {"Trap", "Gauntlet"} },
	{ name = "Sparkle", emoji = "✨", effect = "Sparkle", tools = {"Gauntlet"} }
}

local totalWeight = 0
for _, r in ipairs(Config.RARITIES) do
	totalWeight = totalWeight + (r.spawnChance or 10)
end

local function rollRarity()
	local roll = math.random() * totalWeight
	local cumulative = 0
	for _, r in ipairs(Config.RARITIES) do
		cumulative = cumulative + (r.spawnChance or 10)
		if roll <= cumulative then
			return r
		end
	end
	return Config.RARITIES[1]
end

local function rollType()
	return BRAINROT_TYPES[math.random(1, #BRAINROT_TYPES)]
end

-- ============================================
-- CATCH CHANCE BY RARITY
-- ============================================
local CATCH_CHANCES = {
	Common = 1.0,
	Uncommon = 0.85,
	Rare = 0.65,
	Epic = 0.40,
	Legendary = 0.20,
}

local function getCatchChance(rarityName, toolTier)
	local base = CATCH_CHANCES[rarityName] or 1.0
	local tierBonus = ((toolTier or 1) - 1) * 0.10
	return math.min(base + tierBonus, 1.0)
end

-- ============================================
-- BILLBOARD GUI
-- ============================================
local function createBillboard(part, brainrotType, rarity)
	local bbg = Instance.new("BillboardGui")
	bbg.Size = UDim2.new(5, 0, 2.5, 0)
	bbg.StudsOffset = Vector3.new(0, 4, 0)
	bbg.AlwaysOnTop = false
	bbg.MaxDistance = 80
	bbg.Parent = part

	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, 0, 1, 0)
	frame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
	frame.BackgroundTransparency = 0.2
	frame.Parent = bbg
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
	local stroke = Instance.new("UIStroke", frame)
	stroke.Color = rarity.color
	stroke.Thickness = 2

	local typeLabel = Instance.new("TextLabel")
	typeLabel.Size = UDim2.new(1, 0, 0.5, 0)
	typeLabel.BackgroundTransparency = 1
	typeLabel.Text = brainrotType.emoji .. " " .. brainrotType.name
	typeLabel.TextColor3 = Color3.new(1, 1, 1)
	typeLabel.Font = Enum.Font.GothamBold
	typeLabel.TextScaled = true
	typeLabel.Parent = frame

	local rarityLabel = Instance.new("TextLabel")
	rarityLabel.Size = UDim2.new(1, 0, 0.3, 0)
	rarityLabel.Position = UDim2.new(0, 0, 0.5, 0)
	rarityLabel.BackgroundTransparency = 1
	rarityLabel.Text = "⭐ " .. rarity.name .. " | " .. rarity.points .. " pts"
	rarityLabel.TextColor3 = rarity.color
	rarityLabel.Font = Enum.Font.GothamMedium
	rarityLabel.TextScaled = true
	rarityLabel.Parent = frame

	local toolLabel = Instance.new("TextLabel")
	toolLabel.Size = UDim2.new(1, 0, 0.2, 0)
	toolLabel.Position = UDim2.new(0, 0, 0.8, 0)
	toolLabel.BackgroundTransparency = 1
	toolLabel.Text = "🛠️ " .. table.concat(brainrotType.tools, ", ")
	toolLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
	toolLabel.Font = Enum.Font.Gotham
	toolLabel.TextScaled = true
	toolLabel.Parent = frame
end

-- ============================================
-- VISUAL EFFECTS
-- ============================================
local function applyEffects(part, brainrotType, rarity)
	if not part:GetAttribute("HasTexture") then
		task.spawn(function()
			while part and part.Parent do
				TweenService:Create(part, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true), {Color = rarity.color}):Play()
				task.wait(1.6)
			end
		end)
	end

	local attachment = Instance.new("Attachment", part)

	if brainrotType.effect == "Splash" then
		local p = Instance.new("ParticleEmitter", attachment)
		p.Color = ColorSequence.new(Color3.fromRGB(100, 150, 255))
		p.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0)})
		p.Rate = 15; p.Speed = NumberRange.new(2, 5); p.Lifetime = NumberRange.new(0.5, 1)
	elseif brainrotType.effect == "Feathers" then
		local p = Instance.new("ParticleEmitter", attachment)
		p.Color = ColorSequence.new(Color3.fromRGB(255, 255, 230))
		p.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0)})
		p.Rate = 8; p.Speed = NumberRange.new(1, 3); p.SpreadAngle = Vector2.new(180, 180); p.Lifetime = NumberRange.new(1, 2)
	elseif brainrotType.effect == "Smoke" then
		local p = Instance.new("ParticleEmitter", attachment)
		p.Color = ColorSequence.new(Color3.fromRGB(50, 50, 50))
		p.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 2)})
		p.Rate = 10; p.Speed = NumberRange.new(0.5, 2)
		p.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1)})
		p.Lifetime = NumberRange.new(1, 2)
	elseif brainrotType.effect == "Sparkle" then
		local p = Instance.new("ParticleEmitter", attachment)
		p.Color = ColorSequence.new(Color3.fromRGB(255, 215, 0))
		p.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0)})
		p.Rate = 20; p.Speed = NumberRange.new(3, 6); p.SpreadAngle = Vector2.new(360, 360)
		p.Lifetime = NumberRange.new(0.3, 0.8); p.LightEmission = 1
	end
end

-- ============================================
-- WALKING / RUNNING AI
-- ============================================
local function applyMovementAI(part, rarity, brainrotType)
	-- Remove old clunky body objects
	for _, c in ipairs(part:GetChildren()) do
		if c:IsA("BodyVelocity") or c:IsA("BodyGyro") or c:IsA("BodyForce") then c:Destroy() end
	end

	-- Attachment for Aligns
	local att = Instance.new("Attachment", part)
	
	-- AlignPosition for smooth target tracking
	local ap = Instance.new("AlignPosition", part)
	ap.Attachment0 = att
	ap.Mode = Enum.PositionAlignmentMode.OneAttachment
	ap.MaxForce = 1e6
	ap.Responsiveness = 5
	ap.Position = part.Position

	-- AlignOrientation for smooth rotation
	local ao = Instance.new("AlignOrientation", part)
	ao.Attachment0 = att
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.MaxTorque = 1e6
	ao.Responsiveness = 10
	ao.CFrame = part.CFrame

	local speed = rarity.speed * 0.7 -- Slower as requested
	local MAX_RADIUS = CATCH_ZONE_RADIUS * 0.9

	task.spawn(function()
		local wanderTarget = part.Position
		local stateTimer = 0
		
		while part and part.Parent do
			local partPos = part.Position
			local distFromCenter = Vector3.new(partPos.X, 0, partPos.Z).Magnitude
			local jailbreakActive = workspace:GetAttribute("JailbreakActive") == true
			local currentMaxRadius = jailbreakActive and 220 or MAX_RADIUS
			local currentSpeed = jailbreakActive and (speed * 2.5) or speed

			-- Flee or target logic
			local closest, closestDist = nil, math.huge
			for _, plr in ipairs(Players:GetPlayers()) do
				local c = plr.Character
				local r = c and c:FindFirstChild("HumanoidRootPart")
				local h = c and c:FindFirstChildOfClass("Humanoid")
				if r and h and h.Health > 0 then
					local d = (partPos - r.Position).Magnitude
					if d < closestDist then closestDist = d; closest = r end
				end
			end

			if jailbreakActive and distFromCenter < 90 then
				-- Escaping prison: run directly outwards!
				local dir = distFromCenter > 2 and Vector3.new(partPos.X, 0, partPos.Z).Unit or Vector3.new(math.cos(math.random()*6), 0, math.sin(math.random()*6))
				wanderTarget = dir * 180
				ap.Position = wanderTarget
				ao.CFrame = CFrame.lookAt(partPos, partPos + dir)
			elseif closest and closestDist <= 35 then
				-- Flee from player
				local fleeDir = (partPos - closest.Position).Unit
				fleeDir = Vector3.new(fleeDir.X, 0, fleeDir.Z).Unit
				local targetPos = partPos + fleeDir * currentSpeed * 2
				if targetPos.Magnitude > currentMaxRadius then
					targetPos = targetPos.Unit * currentMaxRadius
				end
				wanderTarget = targetPos
				ap.Position = wanderTarget
				ao.CFrame = CFrame.lookAt(partPos, wanderTarget)
			elseif stateTimer > 4 or (partPos - wanderTarget).Magnitude < 6 then
				-- Wander state
				if not jailbreakActive and distFromCenter > 76 and not part:FindFirstChild("RUNNER") then
					-- If jailbreak is over and we are outside the prison, head back to prison!
					wanderTarget = Vector3.new(math.random(-20, 20), partPos.Y, math.random(-20, 20))
				else
					local minWander = jailbreakActive and 90 or 5
					local maxWander = jailbreakActive and 200 or 70
					local a = math.random() * math.pi * 2
					local d = math.random(minWander, maxWander)
					wanderTarget = Vector3.new(math.cos(a) * d, partPos.Y, math.sin(a) * d)
				end
				stateTimer = 0
			end

			-- Clamp target y coordinate
			wanderTarget = Vector3.new(wanderTarget.X, partPos.Y, wanderTarget.Z)
			ap.Position = wanderTarget
			
			stateTimer = stateTimer + 0.5
			task.wait(0.5)
		end
	end)
end

-- ============================================
-- TOOL CATEGORY DETECTION
-- ============================================
local function getPlayerToolInfo(player)
	local character = player.Character
	if not character then return nil, 1 end
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Tool") then
			return child:GetAttribute("Category") or "Net", child:GetAttribute("Tier") or 1
		end
	end
	return nil, 1
end

local function canCatchWithTool(player, brainrotType)
	local toolCat, toolTier = getPlayerToolInfo(player)
	if not toolCat then return false, 1 end
	for _, allowed in ipairs(brainrotType.tools) do
		if toolCat == allowed then return true, toolTier end
	end
	if toolCat == "Glove" then return true, math.max(1, toolTier - 1) end
	return false, toolTier
end

-- ============================================
-- SPAWN BRAINROT
-- ============================================
local function spawnBrainrot(isEscaped)
	if #BrainrotsFolder:GetChildren() >= MAX_BRAINROTS then return end
	if #brainrotAssets == 0 then return end

	local rarity = rollRarity()
	local brainrotType = rollType()
	local chosenData = pickAsset()

	local rot = Instance.new("Part")
	rot.Name = "Brainrot_" .. rarity.name .. "_" .. brainrotType.name
	rot.Size = Vector3.new(3, 3, 3)
	rot.Material = Enum.Material.SmoothPlastic

	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.FileMesh
	mesh.MeshId = chosenData.MeshId

	local hasTexture = chosenData.TextureID and chosenData.TextureID ~= "" and chosenData.TextureID ~= "rbxassetid://"
	if hasTexture then
		mesh.TextureId = chosenData.TextureID
		rot.Color = Color3.new(1, 1, 1)
		rot:SetAttribute("HasTexture", true)
	else
		rot.Color = rarity.color
		rot:SetAttribute("HasTexture", false)
	end

	mesh.Scale = Vector3.new(1, 1, 1)
	mesh.Parent = rot

	if rarity.name == "Legendary" or rarity.name == "Epic" then
		local light = Instance.new("PointLight", rot)
		light.Color = rarity.color; light.Range = 20; light.Brightness = 3
	end

	rot:SetAttribute("Rarity", rarity.name)
	rot:SetAttribute("Type", brainrotType.name)
	rot:SetAttribute("Points", rarity.points)
	rot:SetAttribute("AssetName", chosenData.Name)

	local angle = math.random() * math.pi * 2
	local dist = isEscaped and math.random(100, 180) or math.random(5, 65)
	local spawnY = brainrotType.name == "Flying" and math.random(15, 30) or 4
	rot.Position = Vector3.new(math.cos(angle) * dist, spawnY, math.sin(angle) * dist)
	rot.Anchored = false
	rot.CanCollide = true
	rot.Parent = BrainrotsFolder

	createBillboard(rot, brainrotType, rarity)
	
	-- Floating/Rotating animation
	task.spawn(function()
		local startPos = rot.Position
		local offset = math.random() * math.pi * 2
		while rot and rot.Parent do
			local y = math.sin(tick() * 2 + offset) * 0.5
			if not rot.Anchored then
				-- If physics is on, we might not want to override position, 
				-- but for brainrots they are usually floating anyway.
				rot.CFrame = rot.CFrame * CFrame.Angles(0, 0.05, 0)
			end
			task.wait()
		end
	end)
	
	if isEscaped then
		local tag = Instance.new("BillboardGui", rot)
		tag.Size = UDim2.new(0, 150, 0, 50)
		tag.StudsOffset = Vector3.new(0, 7, 0)
		tag.AlwaysOnTop = true
		local tl = Instance.new("TextLabel", tag)
		tl.Size = UDim2.new(1,0,1,0)
		tl.BackgroundTransparency = 1
		tl.Text = "🏃 ESCAPED!"
		tl.TextColor3 = Color3.fromRGB(255, 50, 50)
		tl.TextScaled = true
		tl.Font = Enum.Font.GothamBold
		local stroke = Instance.new("UIStroke", tl)
		stroke.Thickness = 2
	end
	
	applyEffects(rot, brainrotType, rarity)
	applyMovementAI(rot, rarity, brainrotType)

	local debounce = false
	rot.Touched:Connect(function(hit)
		if debounce then return end
		local character = hit.Parent
		if not character then return end
		if character:IsA("Tool") then character = character.Parent end
		if not character then return end

		local player = Players:GetPlayerFromCharacter(character)
		if not player then return end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then return end

		local canCatch, toolTier = canCatchWithTool(player, brainrotType)
		if not canCatch then
			local ev = ReplicatedStorage:FindFirstChild("Events")
			if ev and ev:FindFirstChild("NotifyEvent") then
				ev.NotifyEvent:FireClient(player, "❌ Wrong tool! " .. brainrotType.name .. " needs: " .. table.concat(brainrotType.tools, " or "))
			end
			local hrp = character:FindFirstChild("HumanoidRootPart")
			if hrp then hrp.AssemblyLinearVelocity = (hrp.Position - rot.Position).Unit * 50 + Vector3.new(0, 30, 0) end
			return
		end

		-- Rarity catch chance
		local chance = getCatchChance(rarity.name, toolTier)
		if math.random() > chance then
			debounce = true
			local ev = ReplicatedStorage:FindFirstChild("Events")
			if ev and ev:FindFirstChild("NotifyEvent") then
				ev.NotifyEvent:FireClient(player, "💨 " .. rarity.name .. " " .. brainrotType.name .. " escaped! (" .. math.floor(chance*100) .. "% chance)")
			end
			
			local tag = Instance.new("BillboardGui", rot)
			tag.Size = UDim2.new(0, 100, 0, 50)
			tag.StudsOffset = Vector3.new(0, 5, 0)
			tag.AlwaysOnTop = true
			local tl = Instance.new("TextLabel", tag)
			tl.Size = UDim2.new(1,0,1,0)
			tl.BackgroundTransparency = 1
			tl.Text = "ESCAPED!"
			tl.TextColor3 = Color3.new(1, 0, 0)
			tl.TextScaled = true
			tl.Font = Enum.Font.GothamBold
			
			local bv = rot:FindFirstChildOfClass("BodyVelocity")
			local hrp = character:FindFirstChild("HumanoidRootPart")
			if bv and hrp then bv.Velocity = (rot.Position - hrp.Position).Unit * rarity.speed * 3 end
			task.wait(1.5)
			debounce = false
			return
		end

		debounce = true

		local multiplier = (player:FindFirstChild("RiskMultiplier") and player.RiskMultiplier.Value) or 1
		local foodMult = player:GetAttribute("PointMultiplier") or 1
		multiplier = multiplier * foodMult

		-- SFX
		local sfx = Workspace:FindFirstChild("SFX_Catch")
		if not sfx then
			sfx = Instance.new("Sound")
			sfx.Name = "SFX_Catch"
			sfx.SoundId = "rbxassetid://138090596" -- Cash register / Success chime
			sfx.Volume = 0.5
		end
		local c = sfx:Clone(); c.Parent = hit; c:Play(); Debris:AddItem(c, 2)

		-- Particles & Flash Light
		local att = Instance.new("Attachment", hit)
		local p = Instance.new("ParticleEmitter", att)
		p.Color = ColorSequence.new(rarity.color)
		p.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.5), NumberSequenceKeypoint.new(1, 0)})
		p.Rate = 0; p.Speed = NumberRange.new(5, 14); p.SpreadAngle = Vector2.new(360, 360)
		p.Lifetime = NumberRange.new(0.4, 0.8); p.LightEmission = 0.85
		p:Emit(45)

		local catchLight = Instance.new("PointLight", att)
		catchLight.Color = rarity.color
		catchLight.Brightness = 15
		catchLight.Range = 25
		task.spawn(function()
			for b = 15, 0, -3 do
				if catchLight and catchLight.Parent then
					catchLight.Brightness = b
				end
				task.wait(0.08)
			end
		end)
		Debris:AddItem(att, 1.5)

		-- Score
		local ls = player:FindFirstChild("leaderstats")
		if ls then
			local b = ls:FindFirstChild("Brainrots")
			if b then b.Value = b.Value + math.floor(rarity.points * multiplier) end
		end

		-- Base Display Slots & Escape Logic
		local MapFolder = Workspace:FindFirstChild("CatchABrainrot_ProceduralMap")
		if MapFolder then
			for _, base in ipairs(MapFolder:GetChildren()) do
				if base.Name:match("PlayerBase") and base:FindFirstChild("Owner") and base.Owner.Value == player then
					local slots = base:FindFirstChild("DisplaySlots")
					if slots then
						for _, slot in ipairs(slots:GetChildren()) do
							if not slot:FindFirstChild("Occupied") then
								local occ = Instance.new("BoolValue", slot)
								occ.Name = "Occupied"
								
								local displayRot = rot:Clone()
								-- Remove components not needed for display
								for _, c in ipairs(displayRot:GetChildren()) do
									if c:IsA("BodyVelocity") or c:IsA("BodyGyro") then c:Destroy() end
								end
								displayRot.Anchored = true
								displayRot.Position = slot.Position + Vector3.new(0, 3, 0)
								displayRot.Parent = slot
								
								-- Escape & Steal Logic
								task.spawn(function()
									local escapeTime = math.random(60, 180) -- 1 to 3 minutes
									if player:FindFirstChild("RiskMultiplier") and player.RiskMultiplier.Value >= 2.0 then
										escapeTime = escapeTime * 0.5 -- 2x faster escapes in Prison Mode!
									end
									local startTime = tick()
									
									-- Steal Listener
									local stealConn
									stealConn = displayRot.Touched:Connect(function(hit)
										local stealer = Players:GetPlayerFromCharacter(hit.Parent)
										if stealer and stealer ~= player then
											-- Check base lockdown!
											if base:FindFirstChild("IsLocked") and base.IsLocked.Value then
												local ev = ReplicatedStorage:FindFirstChild("Events")
												if ev and ev:FindFirstChild("NotifyEvent") then
													ev.NotifyEvent:FireClient(stealer, "🛑 Base is locked! Cannot steal!")
												end
												return
											end
											
											-- Stolen!
											stealConn:Disconnect()
											displayRot:Destroy()
											occ:Destroy()
											
											local sfx = Workspace:FindFirstChild("SFX_Steal")
											if sfx then
												local c = sfx:Clone(); c.Parent = hit.Parent; c:Play(); Debris:AddItem(c, 2)
											end
											
											local sls = stealer:FindFirstChild("leaderstats")
											if sls and sls:FindFirstChild("Brainrots") then
												local stealAmt = math.floor(rarity.points * 0.5)
												sls.Brainrots.Value += stealAmt
												ReplicatedStorage.Events.NotifyEvent:FireClient(stealer, "💰 STOLEN! You got " .. stealAmt .. " points!")
												ReplicatedStorage.Events.NotifyEvent:FireClient(player, "🚨 BRAINROT STOLEN! Someone took your " .. brainrotType.name .. "!")
												-- Show "STOLEN" tag
												local tagPart = Instance.new("Part", Workspace)
												tagPart.Size = Vector3.new(1,1,1); tagPart.Position = slot.Position + Vector3.new(0, 5, 0)
												tagPart.Transparency = 1; tagPart.Anchored = true; tagPart.CanCollide = false
												
												local tag = Instance.new("BillboardGui", tagPart)
												tag.Size = UDim2.new(0, 150, 0, 50); tag.AlwaysOnTop = true
												local tl = Instance.new("TextLabel", tag)
												tl.Size = UDim2.new(1,0,1,0); tl.Text = "STOLEN!"; tl.TextColor3 = Color3.new(1,0,0); tl.TextScaled = true; tl.BackgroundTransparency = 1
												Debris:AddItem(tagPart, 3)
											end
										end
									end)

									while tick() - startTime < escapeTime do
										task.wait(1)
										if not displayRot or not displayRot.Parent then break end
									end

									if displayRot and displayRot.Parent then
										-- Escaped!
										stealConn:Disconnect()
										displayRot:Destroy()
										occ:Destroy()
										
										ReplicatedStorage.Events.NotifyEvent:FireClient(player, "💨 " .. brainrotType.name .. " escaped from your base!")
										
										-- Show "ESCAPED" tag
										local tagPart = Instance.new("Part", Workspace)
										tagPart.Size = Vector3.new(1,1,1); tagPart.Position = slot.Position + Vector3.new(0, 5, 0)
										tagPart.Transparency = 1; tagPart.Anchored = true; tagPart.CanCollide = false
										
										local tag = Instance.new("BillboardGui", tagPart)
										tag.Size = UDim2.new(0, 150, 0, 50); tag.AlwaysOnTop = true
										local tl = Instance.new("TextLabel", tag)
										tl.Size = UDim2.new(1,0,1,0); tl.Text = "ESCAPED!"; tl.TextColor3 = Color3.fromRGB(255, 165, 0); tl.TextScaled = true; tl.BackgroundTransparency = 1
										Debris:AddItem(tagPart, 3)
										
										-- Spawn it back into the wild
										spawnBrainrot(true)
									end
								end)
								break
							end
						end
					end
					break
				end
			end
		end

		-- Success!
		local ev = ReplicatedStorage:FindFirstChild("Events")
		if ev and ev:FindFirstChild("NotifyEvent") then
			ev.NotifyEvent:FireClient(player, "✅ Caught " .. rarity.name .. " " .. brainrotType.name .. "!")
			if rarity.name == "Legendary" then
				-- Global announcement
				for _, p in ipairs(Players:GetPlayers()) do
					ev.NotifyEvent:FireClient(p, "🌟 " .. player.Name .. " caught a LEGENDARY " .. brainrotType.name .. "! 🌟", Color3.fromRGB(255, 215, 0))
				end
			end
		end

		-- Notify
		if ev and ev:FindFirstChild("BrainrotCollectedEvent") then
			ev.BrainrotCollectedEvent:FireClient(player, brainrotType.emoji .. " " .. rarity.name .. " " .. brainrotType.name .. " caught! +" .. math.floor(rarity.points * multiplier))
		end

		rot:Destroy()
	end)

	local despawnTime = ({Legendary=15, Epic=20, Rare=25})[rarity.name] or 30
	Debris:AddItem(rot, despawnTime)
end

-- ============================================
-- SPAWN LOOP
-- ============================================
task.spawn(function()
	while true do
		local n = #BrainrotsFolder:GetChildren()
		task.wait(1 + (n / MAX_BRAINROTS) * 3)
		spawnBrainrot()
	end
end)

print("[SYSTEM] BrainrotSystem Active! Part+SpecialMesh, Rarity Catch Chance, Tool Detection.")
