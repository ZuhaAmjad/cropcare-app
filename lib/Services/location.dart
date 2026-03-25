import 'dart:convert';
import 'package:http/http.dart' as http;

class LocationService {
  final String apiKey = "dfaed7f60fed46dabe7b04527ef70b65";

  Future<String> getPlaceName(double lat, double lon) async {
    final url =
        "https://api.opencagedata.com/geocode/v1/json?q=$lat+$lon&key=$apiKey";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      String city =
          data['results'][0]['components']['city'] ??
          data['results'][0]['components']['town'] ??
          data['results'][0]['components']['village'] ??
          "Unknown";

      String country = data['results'][0]['components']['country'];

      return "$city, $country";
    } else {
      throw Exception("Failed to get location name");
    }
  }
}





           //    const SizedBox(height: 30),

                /// MAP SECTION
        //        Container(
          //        height: 250, // Slightly taller for better UX
            //      width: double.infinity,
              //    decoration: BoxDecoration(
                //    borderRadius: BorderRadius.circular(12),
                  //  border: Border.all(color: Colors.grey.shade300),
                 // ),
   //               child: ClipRRect(
     //               borderRadius: BorderRadius.circular(12),
       //             child: FlutterMap(
         //             mapController: _mapController,
           //           options: MapOptions(
             //           initialCenter: const latlong.LatLng(
               //           30.3753,
                 //         69.3451,
                   //     ), // Default center (e.g., Pakistan)
                     //   initialZoom: 5,
                       // onTap: (tapPosition, point) {
          //                setState(() {
            //                selectedLocation = point;
              //            });
                //        },
                  //    ),
          //            children: [
              //          TileLayer(
                //          urlTemplate:
                  //            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    //      userAgentPackageName: 'com.cropcare.app',
      //                  ),
        //                if (selectedLocation != null)
          //                MarkerLayer(
            //                markers: [
              //                Marker(
                //                point: selectedLocation!,
                  //              width: 40,
                    //            height: 40,
                      //          child: const Icon(
                        //          Icons.location_on,
                          //        color: Colors.red,
        //                    //      size: 40,
          //                      ),
            //                  ),
              //            ],
    //                      ),
      //                ],
        //            ),
          //        ),
            //    ),