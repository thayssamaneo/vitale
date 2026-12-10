import { Composition } from "remotion";
import { VitaleVideo } from "./vitale-video";

export const MyComposition = () => {
  return (
    <Composition
      id="VitaleWebMobile"
      component={VitaleVideo}
      durationInFrames={30 * 30}
      fps={30}
      width={1920}
      height={1080}
    />
  );
};
