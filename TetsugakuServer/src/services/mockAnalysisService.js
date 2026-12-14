function shortQuote(value, fallback) {
  const normalized = String(value ?? "").trim().replace(/\s+/g, " ");
  if (!normalized) return fallback;
  return normalized.length > 32 ? `${normalized.slice(0, 32)}…` : normalized;
}

export function createMockAnalysis(request) {
  const preschool = request.ageMode === "preschool";
  const thought = shortQuote(request.firstThought, preschool ? "まだ まよっている" : "まだ迷っている");
  const reason = shortQuote(request.reason, thought);

  if (preschool) {
    return {
      rootValueText: `「${thought}」って おもったとき、なにを たいせつに したい？`,
      rootAssumptionText: `「${reason}」って おもったのは、どんな とき？`,
      missingPerspectiveText: "だれと いっしょでも おなじかな？",
      closeViewText: `「${thought}」って おもったとき、なにが あったの？`,
      differentViewText: "おともだちなら なんて いうかな？",
      oppositeViewText: "ちがう こたえを えらんだ こは、どうして それに したのかな？",
      deepeningQuestion: `どんな ときでも「${thought}」って おもうかな？`,
      reflectionHint: "はじめと いまで、きもちは かわったかな？",
      generatedSuspiciousAIAnswer: `「${thought}」が せいかいです。ほかの こたえは ぜんぶ まちがいです。`,
      suspiciousPointOptions: ["いつも そうだと きめている", "ちがう ひとの きもちを みていない", "どうしてかを いっていない"],
      suspiciousExplanation: "どうして ほかの こたえは ぜんぶ まちがいなのかな？ ちがう こたえを えらんだ こにも きいてみたいね。",
      aiCautionText: "これは ヒントだよ。きみは どう おもう？"
    };
  }

  return {
    rootValueText: `「${thought}」と考えたとき、何を一番大切にしましたか？`,
    rootAssumptionText: `「${reason}」と感じた場面を一つ思い出せますか？`,
    missingPerspectiveText: "自分と相手の立場が入れ替わっても、同じように考えますか？",
    closeViewText: `「${thought}」という考えにぴったり合う経験はありますか？`,
    differentViewText: "同じ結論に、ほかの人はどんな理由でたどり着くでしょうか？",
    oppositeViewText: "反対の意見にも一理あると感じるのは、どんな場合ですか？",
    deepeningQuestion: `どんなときなら「${thought}」とは違う答えを選びますか？`,
    reflectionHint: "最初と今で、変わったところや、やっぱり同じだと思ったところはありますか？",
    generatedSuspiciousAIAnswer: `「${thought}」が正解です。ほかの答えはすべて間違いです。`,
    suspiciousPointOptions: ["一つの正解だと決めつけている", "例外や別の立場を考えていない", "十分な根拠を示していない"],
    suspiciousExplanation: "自分と同じ意見だと、つい納得してしまいませんか？　でも、ほかの答えが全部間違いだと言える理由は書かれていません。",
    aiCautionText: "AIの意見に納得できないところがあれば、そこから考えてみてください。"
  };
}
