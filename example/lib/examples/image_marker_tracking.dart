import 'package:ar_flutter_plugin_plus/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin_plus/datatypes/node_types.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_location_manager.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin_plus/models/ar_anchor.dart';
import 'package:ar_flutter_plugin_plus/models/ar_node.dart';
import 'package:ar_flutter_plugin_plus/widgets/ar_view.dart';
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart';

class ImageMarkerTracking extends StatefulWidget {
  const ImageMarkerTracking({Key? key}) : super(key: key);

  @override
  State<ImageMarkerTracking> createState() => _ImageMarkerTrackingState();
}

class _ImageMarkerTrackingState extends State<ImageMarkerTracking> {
  ARSessionManager? arSessionManager;
  ARObjectManager? arObjectManager;
  ARAnchorManager? arAnchorManager;
  ARLocationManager? arLocationManager;

  ARAnchor? anchor;
  ARNode? node;

  void onARViewCreated(
      ARSessionManager arSessionManager,
      ARObjectManager arObjectManager,
      ARAnchorManager arAnchorManager,
      ARLocationManager arLocationManager) {
    this.arSessionManager = arSessionManager;
    this.arObjectManager = arObjectManager;
    this.arAnchorManager = arAnchorManager;
    this.arLocationManager = arLocationManager;

    this.arSessionManager!.onInitialize(
      showFeaturePoints: false,
      showPlanes: false,
      customPlaneTexturePath: "Images/triangle.png",
      showWorldOrigin: false,
      handleTaps: false,
      trackingImagePaths: [
        "Images/augmented-images-earth.jpg",
      ],
    );
    this.arObjectManager!.onInitialize();
    this.arSessionManager!.onImageDetected = onImageDetected;
  }

  void onImageDetected(String imageName, Matrix4 transformation, double width, double height) {
    print("Image detected: $imageName");
    print("Image dimensions: ${width}m x ${height}m");

    // Convert transformation matrix to position
    Vector3 position = transformation.getTranslation();
    print("Image '$imageName' detected at position: $position");

    // Automatically place an object on the detected image with dimensions matching the tracked image
    placeObjectOnImage(imageName, transformation, width, height);
  }

  Future<void> placeObjectOnImage(
      String imageName, Matrix4 transformation, double trackedWidth, double trackedHeight) async {
    try {
      // Create a new anchor at the image position
      var imageAnchor = ARPlaneAnchor(transformation: transformation);

      bool? didAddAnchor = await arAnchorManager!.addAnchor(imageAnchor);
      if (didAddAnchor == true) {
        // Remove any existing anchor and node
        if (anchor != null) {
          arAnchorManager?.removeAnchor(anchor!);
        }
        if (node != null) {
          arObjectManager?.removeNode(node!);
        }

        anchor = imageAnchor;

        // Option 1: Place a 3D model on the detected image
        // var modelUrl = "Models/Chicken_01/Chicken_01.gltf";
        // double scale = 0.05;
        // var imageNode = ARNode(
        //   type: NodeType.localGLTF2,
        //   uri: modelUrl,
        //   transformation: Matrix4(
        //     scale, 0, 0, 0,
        //     0, scale, 0, 0,
        //     0, 0, scale, 0,
        //     0, 0, 0, scale,
        //   ),
        //   position: Vector3(0.0, 0.0, 0.0),
        //   rotation: Vector4(1.0, 0.0, 0.0, 0.0),
        // );

        // Option 2: Place a 2D image on the detected image marker
        // The dimensions are now automatically set to match the tracked image
        var imageUrl = "Images/augmented-images-earth.jpg"; // Path to your image asset
        var imageNode = ARNode(
          type: NodeType.localImage,
          uri: imageUrl,
          transformation: Matrix4.identity(),
          position: Vector3(0.0, 0.0, 0.0),
          rotation: Vector4(1.0, 0.0, 0.0, 0.0),
          data: {
            'width': trackedWidth,  // Automatically use tracked image width
            'height': trackedHeight, // Automatically use tracked image height
          },
        );

        bool? didAddNodeToAnchor =
            await arObjectManager!.addNode(imageNode, planeAnchor: imageAnchor);

        if (didAddNodeToAnchor == true) {
          node = imageNode;
          print("Successfully placed object on image: $imageName with dimensions ${trackedWidth}m x ${trackedHeight}m");
        } else {
          //arSessionManager!.onError("Adding Node to Image Anchor failed");
        }
      } else {
        //arSessionManager!.onError("Adding Image Anchor failed");
      }
    } catch (e) {
      print("Error placing object on image: $e");
    }
  }

  @override
  void dispose() {
    super.dispose();
    arSessionManager!.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Image Marker Tracking'),
      ),
      body: ARView(
        onARViewCreated: onARViewCreated,
        planeDetectionConfig: PlaneDetectionConfig.horizontalAndVertical,
      ),
    );
  }
}
