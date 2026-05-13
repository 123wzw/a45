package main

import (
	"context"
	"fmt"
	"log"
	"net"
	"sync"

	"google.golang.org/grpc"
	pb "shortlink/proto"
)

type server struct {
	pb.UnimplementedShortLinkServiceServer
	mu          sync.Mutex
	links       map[string]string
	visitCounts map[string]int64
	counter     int
}

func (s *server) CreateShortLink(ctx context.Context, req *pb.CreateShortLinkRequest) (*pb.CreateShortLinkResponse, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	
	s.counter++
	shortID := fmt.Sprintf("%d", s.counter)
	s.links[shortID] = req.LongLink
	s.visitCounts[shortID] = 0
	
	log.Printf("Created short link: %s -> %s", shortID, req.LongLink)
	return &pb.CreateShortLinkResponse{ShortId: shortID}, nil
}

func (s *server) GetLongLink(ctx context.Context, req *pb.GetLongLinkRequest) (*pb.GetLongLinkResponse, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	
	longLink, exists := s.links[req.ShortId]
	if !exists {
		return nil, fmt.Errorf("short link not found: %s", req.ShortId)
	}
	
	s.visitCounts[req.ShortId]++
	
	log.Printf("Retrieved long link: %s -> %s (visit count: %d)", req.ShortId, longLink, s.visitCounts[req.ShortId])
	return &pb.GetLongLinkResponse{LongLink: longLink}, nil
}

func (s *server) GetLinkStats(ctx context.Context, req *pb.GetLinkStatsRequest) (*pb.GetLinkStatsResponse, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	
	longLink, exists := s.links[req.ShortId]
	if !exists {
		return nil, fmt.Errorf("short link not found: %s", req.ShortId)
	}
	
	count := s.visitCounts[req.ShortId]
	
	log.Printf("Get stats for %s: visit count = %d", req.ShortId, count)
	return &pb.GetLinkStatsResponse{
		ShortId:    req.ShortId,
		VisitCount: count,
		LongLink:   longLink,
	}, nil
}

func main() {
	lis, err := net.Listen("tcp", ":50051")
	if err != nil {
		log.Fatalf("Failed to listen: %v", err)
	}
	
	s := grpc.NewServer()
	pb.RegisterShortLinkServiceServer(s, &server{
		links:       make(map[string]string),
		visitCounts: make(map[string]int64),
	})
	
	log.Println("Server listening on :50051")
	if err := s.Serve(lis); err != nil {
		log.Fatalf("Failed to serve: %v", err)
	}
}
