#include "ofMain.h"
#include "ofAppNoWindow.h"
#include "ofxUnitTests.h"

class ofApp: public ofxUnitTestsApp {
public:
	void run() override {
		ofPolyline line;
		line.addVertex(0, 0);
		line.addVertex(2, 0);
		const auto sampled = line.getResampledByCount(3);
		ofxTest(!sampled.isClosed(), "An open line stays open");
		if(ofxTest(sampled.size() == 3, "Return the requested number of vertices")) {
			ofxTest(sampled[0] == line[0] && sampled[2] == line[1], "Keep both endpoints");
			ofxTest(sampled[1].x == 1, "Place the middle vertex halfway along the line");
		}

		ofPolyline square;
		square.addVertex(0, 0);
		square.addVertex(1, 0);
		square.addVertex(1, 1);
		square.addVertex(0, 1);
		square.close();
		const auto loop = square.getResampledByCount(4);
		ofxTest(loop.isClosed(), "A closed line stays closed");
		ofxTest(loop.getVertices() == square.getVertices(), "Sample all four corners without repeating the first");

		ofPolyline point;
		point.addVertex(1, 2);
		ofxTest(point.getResampledByCount(3).getVertices() == point.getVertices(), "Keep zero-length lines unchanged");
	}
};

//========================================================================
int main() {
	ofInit();
	auto window = std::make_shared<ofAppNoWindow>();
	auto app = std::make_shared<ofApp>();
	ofRunApp(window, app);
	return ofRunMainLoop();
}
