/// Determines which types of nodes the plugin supports
enum NodeType {
  localGLTF2, // Node with renderable with fileending .gltf in the Flutter asset folder
  localGLB, // Node with renderable with fileending .glb in the Flutter asset folder
  webGLB, // Node with renderable with fileending .glb loaded from the internet during runtime
  fileSystemAppFolderGLB, // Node with renderable with fileending .glb in the documents folder of the current app
  fileSystemAppFolderGLTF2, // Node with renderable with fileending .gltf in the documents folder of the current app
  localImage, // Node with 2D image (PNG/JPG) from Flutter asset folder
  webImage, // Node with 2D image (PNG/JPG) loaded from the internet during runtime
  fileSystemAppFolderImage, // Node with 2D image (PNG/JPG) in the documents folder of the current app
}
