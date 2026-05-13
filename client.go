package main

import (
	"context"
	"log"
	"time"

	"google.golang.org/grpc"
	pb "shortlink/proto"
)

func main() {
	conn, err := grpc.Dial("localhost:50051", grpc.WithInsecure(), grpc.WithBlock())
	if err != nil {
		log.Fatalf("Failed to connect: %v", err)
	}
	defer conn.Close()
	
	c := pb.NewShortLinkServiceClient(conn)
	
	ctx, cancel := context.WithTimeout(context.Background(), time.Second*10)
	defer cancel()
	
	testLinks := []struct {
		longLink    string
		visitTimes  int
	}{
		{"https://www.google.com", 3},
		{"https://www.github.com", 5},
		{"https://www.example.com", 2},
	}
	
	for _, test := range testLinks {
		r, err := c.CreateShortLink(ctx, &pb.CreateShortLinkRequest{LongLink: test.longLink})
		if err != nil {
			log.Fatalf("Could not create short link: %v", err)
		}
		shortID := r.GetShortId()
		log.Printf("[创建] %s -> %s", shortID, test.longLink)
		
		for i := 0; i < test.visitTimes; i++ {
			_, err := c.GetLongLink(ctx, &pb.GetLongLinkRequest{ShortId: shortID})
			if err != nil {
				log.Fatalf("Could not get long link: %v", err)
			}
		}
		log.Printf("[访问] %s 被访问 %d 次", shortID, test.visitTimes)
		
		stats, err := c.GetLinkStats(ctx, &pb.GetLinkStatsRequest{ShortId: shortID})
		if err != nil {
			log.Fatalf("Could not get link stats: %v", err)
		}
		log.Printf("[统计] %s -> %s, 访问次数: %d", 
			stats.GetShortId(), 
			stats.GetLongLink(), 
			stats.GetVisitCount())
		
		if stats.GetVisitCount() != int64(test.visitTimes) {
			log.Fatalf("Expected visit count %d, but got %d", test.visitTimes, stats.GetVisitCount())
		}
	}
	
	log.Println("========================================")
	log.Println("所有测试通过！访问统计功能正常工作！")
	log.Println("========================================")
}
