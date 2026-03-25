class OnboardingData {
  final String title;
  final String subtitle;
  final String image;
  final String description;

  OnboardingData({
    required this.title,
    required this.subtitle,
    required this.image,
    required this.description,
  });
}

List<OnboardingData> onboardingList = [
  OnboardingData(
    title: "CropCare: Smart Farming",
    subtitle: "Your smart farming companion",
    image: "images/onboard11.png",
    description: "Monitor crops, sensors, and weather — all in one place.",
  ),
  OnboardingData(
    title: "Real-time Crop Monitoring",
    subtitle:
        "Track your crops' health with real-time data from soil moisture, temperature, and weather sensors.",
    image: "images/onboard22.png",
    description:
        "CropCare uses location, weather, and sensors to guide your farming decisions.",
  ),
  OnboardingData(
    title: "Optimize your Harvest",
    subtitle:
        "Smart alerts, crop schedules, and insights to help you optimize your harvest and boost yields.",
    image: "images/onboard33.png",
    description:
        "Receive smart alerts, crop schedules, and insights automatically.",
  ),
];
