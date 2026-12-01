// A phone app for the same posts. Paste this over App.js in a new project at
// snack.expo.dev, put your app's address in ADDRESS, then scan the code with
// the Expo Go app on your phone. If the phone says the SDK is unsupported, pick
// the newest SDK in the bar under the Snack's editor and scan again.
//
// The phone app has no database and no rules of its own. It asks the web app
// for /posts.json, the same address the browser can open, and draws what comes back.
import { useEffect, useState } from "react";
import { FlatList, Image, StyleSheet, Text, View } from "react-native";

// The address of the app on the internet, with no slash at the end.
const ADDRESS = "https://your-app.onrender.com";

export default function App() {
  const [posts, setPosts] = useState([]);
  const [problem, setProblem] = useState(null);

  // Runs once, when the app opens: ask for the posts, keep them.
  useEffect(() => {
    fetch(ADDRESS + "/posts.json")
      .then((response) => response.json())
      .then((data) => setPosts(data))
      .catch((error) => setProblem(error.message));
  }, []);

  return (
    <View style={styles.screen}>
      <View style={styles.bar}>
        <Text style={styles.title}>Tacostagram</Text>
      </View>
      {problem && <Text style={styles.problem}>Couldn't load the posts: {problem}</Text>}
      <FlatList
        data={posts}
        contentContainerStyle={styles.list}
        keyExtractor={(post) => String(post.id)}
        renderItem={({ item }) => (
          <View style={styles.post}>
            {item.author ? <Text style={styles.author}>{item.author}</Text> : null}
            {item.image ? <Image source={{ uri: item.image }} style={styles.image} /> : null}
            {typeof item.likes == "number" ? <Text style={styles.likes}>{item.likes} likes</Text> : null}
            <Text style={styles.body}>{item.body}</Text>
          </View>
        )}
      />
    </View>
  );
}

// The same look as the web app: a grey page, a white bar, each post a white card.
const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: "#f5f5f4" },
  bar: { backgroundColor: "#fff", paddingTop: 56, paddingBottom: 12, paddingHorizontal: 16, borderBottomWidth: 1, borderBottomColor: "#e7e5e4" },
  title: { fontSize: 22, fontWeight: "700", color: "#1c1917" },
  problem: { color: "#b00020", padding: 16 },
  list: { padding: 16 },
  post: { backgroundColor: "#fff", borderRadius: 12, overflow: "hidden", marginBottom: 24, shadowColor: "#000", shadowOpacity: 0.1, shadowRadius: 4, shadowOffset: { width: 0, height: 1 }, elevation: 2 },
  author: { fontSize: 16, fontWeight: "600", color: "#1c1917", paddingHorizontal: 16, paddingVertical: 12 },
  image: { width: "100%", aspectRatio: 1 },
  likes: { fontSize: 14, color: "#78716c", paddingHorizontal: 16, paddingTop: 12 },
  body: { fontSize: 16, color: "#1c1917", padding: 16 },
});
