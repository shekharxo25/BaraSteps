/// Scene light overlay (tokens `widget.sceneLight.*`): pink in the morning,
/// clear at midday, gold in the golden hour and on the goal, dusk at night.
public enum SceneLight: String, CaseIterable, Sendable {
  case morning, midday, golden, night
}
