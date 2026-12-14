てつが君

身近な問いから自分の考えを育てる、iPhone・iPad向けの哲学アプリです。

私自身、分からないことがあると、自分で考える前にAIに答えを聞くようになっていました。そこで、立ち止まって「なぜ？」と考え、自分が大切にしていることを見つけるきっかけを作りたいと思い、てつが君を作りました。

主な機能

「問い」では、「多数決はいつも正しいのか？」などのテーマについて、自分の意見と理由を書きます。別の見方に触れたり、AIの回答例に含まれる決めつけを探したりしたあと、もう一度自分の考えを振り返ります。「まだわからない」からでも始められます。

「ことばの定義ラボ」では、「自由」や「幸せ」など、普段使っている言葉が自分にとってどんな意味を持つのかを考えます。

「考えの木」では、考えた記録が葉になり、自分で見つけて書き残した価値が実になります。木の根元には、記録の中でよく使った言葉が表示されます。主人公と一緒に木を登りながら、考えが変わった過程をたどれます。

主なソースコード
アプリ側のファイルは Tetsugaku/Tetsugaku フォルダからたどれます。

問いを選ぶ
年代別の問いと回答例　Models/ThemeCatalog.swift

考えを深める
最初の意見と理由の入力　Views/OpinionInputView.swift
回答に合わせた問いかけ　Views/RootAnalysisView.swift
3つの見方の比較　Views/DifferentViewsView.swift
AIの回答例と解説　Views/DoubtAIView.swift

自分の言葉で定義する
ことばの定義ラボ　Views/DefinitionLabView.swift
最初の答えに応じた追加の問い　Models/DefinitionDialogue.swift

考えを振り返る
自分が大切にしている価値の記録　Views/ReflectionView.swift
問いの記録が実になる条件　Models/ThinkingSession.swift

考えの木に表示する
葉と実の分類　Models/ThoughtTreeCluster.swift
よく使う言葉の集計　Services/ThoughtRootAnalyzer.swift
木の表示　Views/ThoughtTreeView.swift

哲学に親しむ
哲学者ダジャレカード　Views/FunBookViews.swift
哲学クイズ　Views/PhilosophyQuizView.swift

AIを使う場合
アプリからの送信と結果の受け取り　Services/ServerAIAnalysisService.swift
サーバーでの分析依頼の受付　TetsugakuServer/src/routes/analyze.js
OpenAIへの質問や見方の生成依頼　TetsugakuServer/src/services/openAIAnalysisService.js

AIの設定
環境変数 OPENAI_API_KEY に自分のAPIキーを、OPENAI_MODEL に利用するモデル名を設定します。
