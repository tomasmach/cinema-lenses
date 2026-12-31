"""Graphs the game runs when a script starts their action. VIEW is the camera view of a frozen scene: it belongs to an entity, takes its
angle from the argument and, unlike System.SetViewCameraFov, sees as far as the game itself. PLAYER_VIEW gives
the picture to the view of the player, also in a cutscene that has a view of its own."""
VIEW='CinemaLensesView'
PLAYER_VIEW='CinemaLensesPlayerView'
NODES=[('UI:Action:Start','UseAsState="0"'),('Entity:FindEntityByName',f'Name="{VIEW}"'),('Math:SetNumber','in="0"'),('Camera:View','entityId="0" FOV="60" Blend="0"'),('UI:Action:End','UseAsState="0"')]
#: From node and port to node and port. The angle always comes together with Enable: alone it would reach a view that may not exist.
EDGES=[(1,'StartAction',2,'Set'),(1,'Args',3,'in'),(2,'EntityId',4,'entityId'),(2,'EntityId',3,'set'),(3,'out',4,'FOV'),(3,'out',4,'Enable'),(4,'OnEnable',5,'EndAction')]
def graph(nodes,edges):
    return ('<Graph>\n\t<Nodes>\n'
 +''.join(f'\t\t<Node Id="{i}" Class="{name}" pos="{i*250},0,0" flags="0">\n\t\t\t<Inputs {inputs} />\n\t\t</Node>\n' for i,(name,inputs) in enumerate(nodes,1))+'\t</Nodes>\n\t<Edges>\n'
 +''.join(f'\t\t<Edge nodeIn="{to}" nodeOut="{at}" portIn="{into}" portOut="{out}" enabled="1" />\n' for at,out,to,into in edges)+'\t</Edges>\n</Graph>\n')
FILES={f'Libs/UI/UIActions/{VIEW}.xml':graph(NODES,EDGES)}|{f'Libs/UI/UIActions/{PLAYER_VIEW}.xml':graph([NODES[0],('Camera:View','entityId="0" FOV="60" Blend="0" BlendStartIsPlayer="1"'),NODES[4]],[(1,'StartAction',2,'Disable'),(2,'OnDisable',3,'EndAction')])}
