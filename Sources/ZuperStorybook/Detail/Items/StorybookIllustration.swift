import SwiftUI
import Zuper

struct StorybookIllustration {

    static var basic: some View {
        VStack(alignment: .leading, spacing: .medium) {
            Card(showBorder: false) {
                Image("ic_time", bundle: .current).resizable().scaledToFit().frame(maxHeight: 200).frame(maxWidth: .infinity)
                    .border(Color.cloudNormal)
            }

            Card(showBorder: false) {
                VStack {
                    Text("Frame - Center (default)", size: .small)
                    Image("ic_time", bundle: .current).resizable().scaledToFit().frame(maxHeight: 80).frame(maxWidth: .infinity, alignment: .center)
                        .border(Color.cloudNormal)
                }

                VStack {
                    Text("Frame - Leading", size: .small)
                    Image("ic_time", bundle: .current).resizable().scaledToFit().frame(maxHeight: 80).frame(maxWidth: .infinity, alignment: .leading)
                        .border(Color.cloudNormal)
                }

                VStack {
                    Text("Frame - Trailing", size: .small)
                    Image("ic_time", bundle: .current).resizable().scaledToFit().frame(maxHeight: 80).frame(maxWidth: .infinity, alignment: .trailing)
                        .border(Color.cloudNormal)
                }

                VStack {
                    Text("Resizeable", size: .small)
                    Image("ic_time", bundle: .current).resizable().scaledToFit()
                        .frame(height: 80)
                        .border(Color.cloudNormal)
                }
            }

            Card(showBorder: false) {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Leading", size: .small)
                        Image("ic_time", bundle: .current).resizable().scaledToFit().frame(maxHeight: 30).frame(maxWidth: .infinity, alignment: .leading)
                            .border(Color.cloudNormal)
                    }

                    VStack(alignment: .leading) {
                        Text("Center", size: .small)
                        Image("ic_time", bundle: .current).resizable().scaledToFit().frame(maxHeight: 30).frame(maxWidth: .infinity, alignment: .center)
                            .border(Color.cloudNormal)
                    }

                    VStack(alignment: .leading) {
                        Text("Resizeable", size: .small)
                        Image("ic_time", bundle: .current).resizable().scaledToFit()
                            .frame(height: 30)
                            .border(Color.cloudNormal)
                    }

                    VStack(alignment: .leading) {
                        Text("Trailing", size: .small)
                        Image("ic_time", bundle: .current).resizable().scaledToFit().frame(maxHeight: 30).frame(maxWidth: .infinity, alignment: .trailing)
                            .border(Color.cloudNormal)
                    }
                }
            }

            Card(showBorder: false) {
                HStack(alignment: .top, spacing: .medium) {
                    VStack(alignment: .leading) {
                        Text("Width = 80", size: .small)
                        Image("ic_time", bundle: .current).resizable().scaledToFit()
                            .frame(width: 80)
                            .border(Color.cloudNormal)
                    }

                    VStack(alignment: .leading) {
                        Text("Height = 80", size: .small)
                        Image("ic_time", bundle: .current).resizable().scaledToFit()
                            .frame(height: 80)
                            .border(Color.cloudNormal)
                    }
                }

                VStack(alignment: .leading) {
                    Text("Width = 80, Height = 80", size: .small)
                    Image("ic_time", bundle: .current).resizable().scaledToFit()
                        .frame(width: 80, height: 80)
                        .border(Color.cloudNormal)
                }
            }
        }
        .previewDisplayName("Mixed sizes")
    }
}

struct StorybookIllustrationPreviews: PreviewProvider {

    static var previews: some View {
        ZuperPreviewWrapper {
            StorybookIllustration.basic
        }
    }
}
