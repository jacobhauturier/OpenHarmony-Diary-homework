import { promptAction } from '@kit.ArkUI';

// 1. 数据模型
class DiaryModel {
  id: number;
  content: string;
  date: string;

  constructor(content: string) {
    this.id = new Date().getTime();
    this.content = content;
    this.date = new Date().toLocaleString();
  }
}

// 2. 将弹窗剥离为独立的自定义组件 (官方推荐写法，解决点击无反应问题)
@CustomDialog
struct AddDiaryDialog {
  controller: CustomDialogController;
  // 定义一个回调函数，把输入的内容传回主页面
  confirm: (content: string) => void = (content: string) => {};

  @State tempContent: string = '';

  build() {
    Column() {
      Text("写日记")
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 20, bottom: 10 })

      TextArea({ placeholder: '今天发生了什么...', text: this.tempContent })
        .height(150)
        .onChange((value: string) => {
          this.tempContent = value;
        })
        .margin({ bottom: 20 })

      Row() {
        Button("取消")
          .backgroundColor('#E5E5E5')
          .fontColor(Color.Black)
          .onClick(() => {
            this.controller.close();
          })
          .width('40%')

        Button("保存")
          .onClick(() => {
            if (this.tempContent.trim() !== '') {
              this.confirm(this.tempContent); // 调用回调保存数据
              this.controller.close();
            } else {
              promptAction.showToast({ message: '内容不能为空哦' });
            }
          })
          .width('40%')
      }
      .justifyContent(FlexAlign.SpaceAround)
      .width('100%')
      .margin({ bottom: 20 })
    }
    .backgroundColor(Color.White)
    .borderRadius(20)
    .padding(15)
    .width('90%')
  }
}

@Entry
@Component
struct Index {
  @State diaries: DiaryModel[] = [];

  // 初始化弹窗控制器，绑定上面的自定义组件
  dialogController: CustomDialogController = new CustomDialogController({
    builder: AddDiaryDialog({
      confirm: (content: string) => {
        this.saveDiary(content);
      }
    }),
    alignment: DialogAlignment.Bottom,
    offset: { dx: 0, dy: -20 },
    autoCancel: true
  })

  // 保存日记的逻辑
  saveDiary(content: string) {
    this.diaries.unshift(new DiaryModel(content));
    promptAction.showToast({ message: '日记保存成功！' });
  }

  // 列表项左滑删除按钮
  @Builder
  itemEnd(index: number) {
    Button({ type: ButtonType.Circle }) {
      Text("删除")
        .fontColor(Color.White)
        .fontSize(13)
    }
    .onClick(() => {
      this.diaries.splice(index, 1);
      promptAction.showToast({ message: '已删除' });
    })
    .backgroundColor(Color.Red)
    .width(40)
    .height(40)
    .margin(10)
  }

  build() {
    // 使用 Stack 布局，这是处理悬浮按钮最稳妥的方式
    Stack({ alignContent: Alignment.BottomEnd }) {

      // 底层：主内容
      Column() {
        Row() {
          Text("我的日记")
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
        }
        .width('100%')
        .padding(20)
        .backgroundColor('#F1F3F5')

        if (this.diaries.length === 0) {
          Column() {
            Text("还没有日记，快去记录吧！")
              .fontColor(Color.Gray)
              .margin({ top: 100 })
          }
          .height('80%')
          .width('100%')
        } else {
          List({ space: 12 }) {
            ForEach(this.diaries, (item: DiaryModel, index: number) => {
              ListItem() {
                Column({ space: 8 }) {
                  Text(item.date)
                    .fontSize(14)
                    .fontColor('#999999')
                    .width('100%')
                  Text(item.content)
                    .fontSize(18)
                    .fontColor('#333333')
                    .width('100%')
                    .maxLines(3)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
                .padding(16)
                .backgroundColor(Color.White)
                .borderRadius(12)
                .shadow({ radius: 4, color: '#1a000000', offsetY: 2 })
              }
              .swipeAction({ end: this.itemEnd(index) })
            })
          }
          .width('100%')
          .layoutWeight(1)
          .padding({ left: 16, right: 16, top: 10, bottom: 80 }) // 底部留白给按钮
        }
      }
      .width('100%')
      .height('100%')

      // 顶层：悬浮按钮
      Button("+")
        .width(60)
        .height(60)
        .fontSize(30)
        .shadow({ radius: 10 })
        .margin({ right: 20, bottom: 40 }) // 通过 margin 控制位置
        .onClick(() => {
          // 这里添加日志，可以在 DevEco Studio 下方的 Log 窗口看到点击是否生效
          console.info('DiaryApp: Button Clicked');
          this.dialogController.open();
        })
    }
    .height('100%')
    .backgroundColor('#F1F3F5')
  }
}